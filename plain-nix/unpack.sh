#!/usr/bin/env bash
# Nix without the installer, for a Linux job that only fetches finished, signed packages by their store path.
#
# The official archive of Nix, checked against SHA256SUMS, is unpacked into a store that belongs to the user of the job.
# No service, no build users, nothing to start: about 1 s instead of about 9 s with the Determinate installer. Nix checks
# the signature of every package it fetches, as always.
#
# There is no sandbox here, so nothing may be built: max-jobs is 0, and a job that needs a build is red. Such a job takes
# the installer. The version is the one that the Dockerfile beside this file names.
#
# Prints ready=true|false to $GITHUB_OUTPUT. When /nix or a nix.conf is there already it touches neither. When anything
# fails it takes away what it wrote itself. Both times it says false, so the caller runs the installer.
#
# Environment: NIX_CONF, the same text that the installer receives. PLAIN_NIX_SUMS names another list of checksums (tests).
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
emit() { [ -z "${GITHUB_OUTPUT:-}" ] || echo "$1" >>"$GITHUB_OUTPUT"; }

unpack() { # in a process of its own, so that set -e really applies
  local work="$1" version file nix
  version="$(sed -n 's|^FROM nixos/nix:\([0-9.]*\)$|\1|p' "$here/Dockerfile")"
  [ -n "$version" ] || { echo "[plain-nix] the Dockerfile names no version" && return 1; }
  file="nix-$version-$(uname -m)-linux.tar.xz"
  local there
  for there in /nix /etc/nix/nix.conf; do
    if [ -e "$there" ] || [ -L "$there" ]; then echo "[plain-nix] $there is there already" && return 1; fi
  done
  grep -F "  $file" "${PLAIN_NIX_SUMS:-$here/SHA256SUMS}" >"$work/sum" || { echo "[plain-nix] SHA256SUMS lacks $file: run plain-nix/raise.sh" && return 1; }
  curl -fsSL --retry 3 --max-time 60 "https://releases.nixos.org/nix/nix-$version/$file" -o "$work/$file"
  (cd "$work" && sha256sum --check --quiet --strict sum)
  mkdir "$work/nix"
  tar -xJf "$work/$file" -C "$work/nix" --strip-components=1
  touch "$work/wrote-nix"
  sudo install -d -o "$(id -u)" -g "$(id -g)" /nix /nix/store /nix/var /nix/var/nix
  mv "$work"/nix/store/* /nix/store/
  nix="$(ls -d /nix/store/*-nix-"$version")"
  sudo install -d /etc/nix
  touch "$work/wrote-conf"
  {
    echo "experimental-features = nix-command flakes"
    grep -v '^lazy-trees' <<<"${NIX_CONF:-}" || true # a setting of Determinate Nix
    echo "# There is no sandbox, so nothing is built here. A job that builds takes the installer of setup-nix."
    echo "max-jobs = 0"
    echo "builders ="
  } | sudo tee /etc/nix/nix.conf >/dev/null
  "$nix/bin/nix-store" --load-db <"$work/nix/.reginfo"
  "$nix/bin/nix" --version
  [ -z "${GITHUB_PATH:-}" ] || echo "$nix/bin" >>"$GITHUB_PATH"
}

if [ "${1:-}" = unpack ]; then
  unpack "$2"
  exit 0
fi
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
if bash "${BASH_SOURCE[0]}" unpack "$work"; then
  emit ready=true
  echo "::notice title=setup-nix::Nix without the installer: this job can fetch packages, not build them"
else
  [ ! -e "$work/wrote-nix" ] || sudo rm -rf /nix
  [ ! -e "$work/wrote-conf" ] || sudo rm -f /etc/nix/nix.conf
  echo "::warning title=setup-nix::Nix could not be unpacked without the installer, so the installer runs"
  emit ready=false
fi
