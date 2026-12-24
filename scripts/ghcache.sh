#!/usr/bin/env bash
# ghcache.sh: keep a Nix dev shell between jobs in GitHub's own cache (GitHub-hosted Linux).
#
#   ghcache.sh key                 print `key=<cache key>` (run from the checkout)
#   ghcache.sh import              use what the cache holds; never fails the job
#   ghcache.sh warm <installable>  evaluate the shell, store it, export (default branch, new key only)
#   ghcache.sh export              export every store path this job added (needs the snapshot taken at job start)
#
# What is cached, by "parts" (DURIAN_GHCACHE_PARTS):
#   inputs    Nix's fetched flake inputs (~/.cache/nix tarball and fetcher caches)
#   sources   the flake inputs as store paths (the *-source paths), as one file store
#   closure   every store path the first `nix develop` added, as one file store (sources included)
#   prefetch  the list of those store paths; at job start they are fetched from the binary
#             caches in the background, while the job goes on
#   shell     durian-shell's saved `nix print-dev-env` script (see bin/durian-shell)
# Only an EXACT key is ever used. The key covers flake.nix, flake.lock, the whole nix/ folder,
# DURIAN_SHELL_PATHS, the Nix version and system, the parts, and this script's version.
# No secret is read or written here. Every failure ends in normal loading with one clear line.
set -uo pipefail
[ "${DURIAN_GHCACHE_DEBUG:-0}" = 1 ] && set -x

SCRIPT_VERSION=2
dir="${DURIAN_GHCACHE_DIR:-$HOME/.durian-nix}"
closure="$dir/closure"
shelldir="$dir/shell"
parts=" ${DURIAN_GHCACHE_PARTS:-sources prefetch shell} "
has() { case "$parts" in *" $1 "*) return 0 ;; *) return 1 ;; esac }
say() { echo "[ghcache] $*" >&2; }
now() { date +%s.%N; }
since() { awk -v a="$1" -v b="$(now)" 'BEGIN { printf "%.1f", b - a }'; }
sources_of() { grep -E -- '-source$' || true; }
# no secret may end up in the cache: the small files (path list, saved shell scripts) are
# scanned for token and key shapes and the whole cache dir is dropped on a hit
scan_secrets() {
  local hit
  hit="$(grep -r -l -E -- 'ghp_[A-Za-z0-9]{20}|gh[osur]_[A-Za-z0-9]{20}|github_pat_[A-Za-z0-9_]{20}|-----BEGIN [A-Z ]*PRIVATE KEY|AKIA[0-9A-Z]{16}|xox[baprs]-[A-Za-z0-9-]{10}' "$dir/paths.txt" "$shelldir" 2>/dev/null || true)"
  if [ -n "$hit" ]; then
    say "::warning::something that looks like a secret is in $hit: the cache is dropped, nothing is saved"
    rm -rf "$dir"
    mkdir -p "$dir"
    return 1
  fi
  return 0
}

case "${1:-}" in
key)
  h="$(
    {
      echo "script=$SCRIPT_VERSION parts=$parts"
      nix --version
      nix config show system
      echo "shells=${DURIAN_GHCACHE_SHELLS:-} suffix=${DURIAN_GHCACHE_SUFFIX:-}"
      # shellcheck disable=SC2086
      for p in flake.nix flake.lock nix ${DURIAN_SHELL_PATHS:-}; do
        if [ -e "$p" ]; then
          find "$p" -type f -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum
          find "$p" -printf '%p %y %m %l\n' | LC_ALL=C sort
        else
          echo "absent:$p"
        fi
      done
    } | sha256sum | cut -c1-40
  )" || {
    say "could not compute the key; no cache this job"
    exit 0
  }
  echo "key=durian-nix-v${SCRIPT_VERSION}-${RUNNER_OS:-Linux}-${RUNNER_ARCH:-X64}-$h"
  ;;

import)
  if [ ! -s "$dir/paths.txt" ]; then
    say "no path list in the cache: normal loading"
    exit 0
  fi
  # 1. the rest of the shell is fetched from the binary caches in the background, at once
  if has prefetch && ! has closure; then
    mapfile -t rest < <(grep -v -E -- '-source$' "$dir/paths.txt" || true)
    if [ "${#rest[@]}" -gt 0 ]; then
      setsid nohup nix-store --realise "${rest[@]}" >"$dir/prefetch.log" 2>&1 &
      say "fetching ${#rest[@]} store paths from the binary caches in the background"
    fi
  fi
  # 2. what the cache file holds goes into the store, a few paths at a time in parallel
  if has closure; then
    mapfile -t wanted <"$dir/paths.txt"
  elif has sources; then
    mapfile -t wanted < <(sources_of <"$dir/paths.txt")
  else
    wanted=()
  fi
  if [ "${#wanted[@]}" -gt 0 ] && [ -d "$closure" ]; then
    s=$(now)
    if printf '%s\n' "${wanted[@]}" | xargs -r -P "${DURIAN_GHCACHE_JOBS:-4}" -n "${DURIAN_GHCACHE_CHUNK:-3}" nix copy --no-check-sigs --from "file://$closure" >"$dir/import.log" 2>&1; then
      say "imported ${#wanted[@]} paths in $(since "$s") s ($(du -sm "$closure" | cut -f1) MB in the cache)"
    else
      say "::warning::import failed (last lines below); normal loading from the caches instead"
      tail -3 "$dir/import.log" 2>/dev/null >&2
      rm -rf "$closure" "$shelldir"
    fi
  fi
  ;;

export)
  s=$(now)
  before="${DURIAN_GHCACHE_BEFORE:-${RUNNER_TEMP:-/tmp}/ghcache-store-before.txt}"
  if [ ! -s "$before" ]; then
    say "::warning::no store snapshot from the start of the job; nothing is cached for this key"
    exit 0
  fi
  # everything this job added to the store since the start of the job: the flake inputs as
  # source paths, the shell and its closure, the bash a saved shell runs with
  mkdir -p "$dir"
  nix path-info --all | LC_ALL=C sort >"$dir/store-now.txt"
  # evaluation also writes thousands of .drv files into the store: not needed, never listed
  new="$(LC_ALL=C comm -13 "$before" "$dir/store-now.txt" | grep -v -E -- '\.drv$' || true)"
  rm -f "$dir/store-now.txt"
  printf '%s\n' "$new" >"$dir/paths.txt"
  scan_secrets || exit 0
  if has closure; then
    tocopy="$new"
  elif has sources; then
    tocopy="$(printf '%s\n' "$new" | sources_of)"
  else
    tocopy=""
  fi
  if [ -z "$tocopy" ]; then
    say "path list exported ($(printf '%s\n' "$new" | wc -l) paths); no store paths copied for these parts"
    exit 0
  fi
  mkdir -p "$closure"
  # shellcheck disable=SC2086
  if nix copy --no-check-sigs --to "file://$closure?compression=${DURIAN_GHCACHE_COMPRESSION:-none}" $tocopy >"$dir/export.log" 2>&1; then
    say "exported in $(since "$s") s ($(printf '%s\n' "$tocopy" | wc -l) of $(printf '%s\n' "$new" | wc -l) paths, $(du -sm "$closure" | cut -f1) MB)"
  else
    say "::warning::export failed; nothing is cached for this key"
    tail -3 "$dir/export.log" >&2
    rm -rf "$closure" "$dir/paths.txt"
  fi
  ;;

warm)
  inst="${2:?installable}"
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  DURIAN_SHELL_CACHE=1 DURIAN_SHELL_DIR="$shelldir" "$here/bin/durian-shell" --warm "$inst" || true
  # make sure the shell and its closure are in the store, whatever durian-shell decided
  nix print-dev-env "$inst" >/dev/null 2>&1 || say "::warning::could not evaluate $inst for the cache"
  "${BASH_SOURCE[0]}" export
  scan_secrets || true
  ;;

*)
  echo "usage: ghcache.sh key|import|warm <installable>|export" >&2
  exit 2
  ;;
esac
