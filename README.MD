# Setup AtomiCloud's Nix Action

Setup AtomiCloud CI Nix (Compatible with Namespace, on Linux **and macOS**).

# Get Started

Instruction

```yaml
name: Example Workflow
on: push
jobs:
  Test:
    runs-on: ubuntu-latest
    steps:
      # change this
      - uses: AtomiCloud/actions.setup-nix@v4
```

## macOS on Namespace runners

`namespacelabs: 'true'` now works on macOS runners (previously macOS callers had to use
`namespacelabs: 'false'` and cold-realize their whole dev-shell closure from
`cache.nixos.org` every run).

macOS's APFS root volume is sealed, so `/nix` cannot be a cache-volume mount the way it is
on Linux. Instead, on macOS the action persists a **local `file://` binary cache** on a
Namespace cache volume:

1. The Namespace cache volume is mounted at `darwin-cache-path` (default `/tmp/nix-cache`).
2. Nix is installed via the Determinate Systems installer with
   `extra-substituters = file://<darwin-cache-path>?priority=10` (plus the usual remote
   caches), `require-sigs = false`, and `fallback = true`.
3. At **end of job** (only on success), a bundled post hook `nix copy --all`s **every valid
   store path** — devShell closures, build-time deps (fixed-output fetches), and anything
   built during the job — back into the `file://` cache. `nix copy` is incremental (already
   -present paths are skipped), so warm runs cost seconds; the one-time cold push of a
   multi-GB store is a few minutes.

This write-back is automatic — callers do **not** add a trailing step.

### Store image fast path (macOS)

On top of the `file://` cache, the action maintains an APFS sparse image
(`<darwin-cache-path>/nix-store.sparseimage`) that **is** a ready-to-use `/nix`:

- **Attach** (job start): if the image exists and passes verification (`sqlite quick_check`
  on the nix db), it is mounted at `/nix` in ~1s — replacing the multi-GB NAR unpack that
  otherwise dominates warm macOS jobs. Any failure discards the image and falls back to the
  plain substitution flow.
- **Detach** (job end, success only): the daemon is stopped and the image detached cleanly
  before the volume commits. Namespace commits volumes only on success, so a crashed job's
  dirty image dies with its fork. The one remaining path to committing a dirty image — a
  successful job whose detach fails — poisons the image with a `.dirty` marker, and the
  next run discards and rebuilds it instead of attaching.
- **Bootstrap**: when no image exists, the post hook creates one from the live store
  (one-time `rsync` at NVMe speed); the next run attaches it.
- The `file://` binary cache stays authoritative as the fallback that can always rebuild
  the image from scratch.

### Required runner labels (caller side)

macOS callers need the same cache-volume label scheme Linux already requires:

```yaml
jobs:
  build:
    runs-on:
      - nscloud-macos-... # your macOS runner, suffixed -with-cache where applicable
      - nscloud-cache-size-20gb # minimum cache size label is 20GB
      - nscloud-cache-tag-atomi-nix-darwin-cache # org convention for darwin
    steps:
      - uses: AtomiCloud/actions.setup-nix@v4
        with:
          namespacelabs: 'true'
      - run: nix develop .#default -c true
```

- `<runner>-with-cache`, `nscloud-cache-size-<N>gb` (min **20**), `nscloud-cache-tag-<name>`.
- Org convention for darwin: `nscloud-cache-tag-atomi-nix-darwin-cache`.

### Operational semantics

- **Commit on success only**: the cache volume commits its new state only when the job
  exits 0. A failed job pushes nothing (the post hook is gated on `success()`) and the
  volume does not commit.
- **Idle expiry**: idle volumes expire after ~14 days. Tag-only release cadences may go
  cold — consider a scheduled warm-up job that runs the shell to refresh the volume.
- **Concurrent matrix jobs** fork the volume and commit last-writer-wins. This is fine when
  the jobs share a closure.
- **No GC**: the `file://` cache is never garbage-collected; it resets only on volume expiry.
- **Safe everywhere**: the post hook is a no-op `notice` (never a failure) on runners
  without the cache volume (e.g. `namespacelabs: 'false'`), if nix is missing, or if the
  cache path is absent/unwritable.

### Other caches persisted

- `~/.cache/nix` (both OSes, Namespace runners): the flake **eval cache** and flake-input
  fetcher cache, so repeat `nix develop`/`nix eval` invocations skip re-evaluation. Note the
  eval cache is keyed by the flake's content hash — it helps repeat invocations of the
  *same* tree (multiple steps in a job, re-runs of a commit), not new commits.
- `lazy-trees = true` on every path: evaluation no longer copies/hashes the whole source
  tree into the store. The **Determinate** installer now runs everywhere (it is the only
  installer whose nix supports the setting); on Namespace Linux the stale install receipt
  persisted on the warm `/nix` volume is dropped before installing over the existing store.

### macOS checkout & case-insensitive APFS

With `fetch-depth: 0`, ALL branch refs are fetched; on case-insensitive APFS, two branches
differing only in case (`Alice/feat-1` vs `alice/feat-2`) collide as loose-ref files and
corrupt the checkout. On macOS the action therefore checks out **shallow, single-ref**
(`fetch-depth: 1`), then deepens only the current ref to full history and fetches tags —
foreign branch refs are never written, so they can never collide. Linux keeps the plain
`fetch-depth: 0` behavior.

> Why not reftable? It would sidestep casing entirely, but nix reads git flakes through
> libgit2, which cannot open reftable repositories (`unsupported extension name
> extensions.refstorage`) — a reftable workspace breaks every flake eval on the runner.

### Security trade-off

The macOS path sets `require-sigs = false`, because paths copied into the local `file://`
cache via `nix copy` are unsigned. This is CI-acceptable and is called out here so it is a
conscious choice. The Linux Namespace path and all `namespacelabs: 'false'` paths are
unchanged and still require signatures.

<!-- prettier-ignore-start -->
<!-- action-docs-inputs -->
## Inputs

| name | description | required | default |
| --- | --- | --- | --- |
| `namespacelabs` | <p>Using Namespace Lab's runners</p> | `false` | `true` |
| `darwin-cache-path` | <p>Mount path for the Namespace cache volume used as a file:// binary cache on macOS</p> | `false` | `/tmp/nix-cache` |
| `checkout` | <p>Whether to checkout the repository</p> | `false` | `true` |
| `short-length` | <p>length for short values</p> | `false` | `7` |
| `github-slug` | <p>Export the GITHUB<em><em></em>SLUG / GITHUB<em></em></em>SHORT environment variables (plain bash, the same variables and rules as rlespinasse/github-slug-action v5). Only release/tagging jobs need them: set 'false' for plain test jobs. The default keeps today's behaviour.</p> | `false` | `true` |
| `fetch-depth` | <p>Linux checkout depth. '0' (default) = full history and every branch and tag. Test/build jobs that never read history can set '1'.</p> | `false` | `0` |
| `deepen` | <p>macOS: after the shallow checkout, fetch the full history of the current ref plus tags (~0.4-1.2 s). Test/build jobs that never read history can set 'false'.</p> | `false` | `true` |
| `warm-bootstrap` | <p>Namespace Linux only. Re-create Nix from the persisted /nix cache volume without running the Determinate installer (~0.4s instead of ~6s). Any verification failure falls back to the installer. Set 'false' to always run the installer.</p> | `false` | `true` |
| `warm-max-age-days` | <p>Namespace Linux only. A persisted Nix install older than this many days is refreshed by the installer instead of being re-used, so the Determinate Nix version still follows the installer</p> | `false` | `7` |
| `devshell-cache` | <p>Namespace Linux, and Namespace macOS when the store image is attached. On by default: durian-shell's dev-shell cache. A repo keeping it on asserts its dev shell depends only on flake.nix, flake.lock and nix/** (plus DURIAN<em>SHELL</em>PATHS): not on <code>self</code>/git metadata, nor on other files. Set 'false' to make durian-shell plain <code>nix develop</code>.</p> | `false` | `true` |
| `devshell-prewarm` | <p>With devshell-cache only. Space-separated installables (e.g. '.#ci .#cd'), written exactly as the jobs pass them to durian-shell. Every job makes sure ALL of them are cached (a miss is evaluated and stored), so a shell used by few jobs is not lost when parallel jobs write the cache volume back last-writer-wins. Empty: each job caches only the shell it runs.</p> | `false` | `""` |
| `devshell-scope` | <p>With devshell-cache only. Which subfolder of the dev-shell cache this job's shells live in (lowercased, other characters become '-', plus a short hash of the exact value). Default: the repository, so repos sharing one cache tag never prune each other's shells (the keep-newest limit counts per scope). Empty: one shared folder, as in v3.8.0.</p> | `false` | `${{ github.repository }}` |
| `store-guard` | <p>Namespace Linux only. Size warnings for the /nix cache volume (at 85% and over the size, where Namespace starts the next job on the tag from an EMPTY volume), the optional store GC below, and an end-of-job notice when the job changed nothing in /nix but will still commit its copy. Never fails the job. 'false' turns all of it off; 'always' also runs it on other Linux runners (self-hosted with a persistent /nix, tests).</p> | `false` | `true` |
| `idle-commit-notice-minutes` | <p>With store-guard. End-of-job notice when the job changed nothing in /nix (no store path, no dev shell) and ran at least this many minutes: Namespace still commits its older copy over what other jobs on the tag wrote, so such jobs may want the nscloud-cache-exp-do-not-commit label. '0': always; 'off': never.</p> | `false` | `0` |
| `flakehub-login` | <p>Log in to FlakeHub with the job's OIDC token on the warm-bootstrap path (only happens when the job has <code>id-token: write</code>). Set 'false' when the job needs OIDC for something else but uses no FlakeHub cache or private flakes: a login without FlakeHub access fails after ~10-30s of retries. The Determinate installer action (cold volume, GitHub-hosted) has no such switch and still logs in whenever the job has OIDC: drop <code>id-token: write</code> from jobs that do not need it.</p> | `false` | `true` |
| `auth-bot-app-id` | <p>App Id for auth bot</p> | `false` | `""` |
| `auth-bot-secret-key` | <p>Private key for auth bot</p> | `false` | `""` |
| `attic` | <p>Configure attic as a substituter. Reads need no token (the cache is public); pushes additionally require attic-token.</p> | `false` | `true` |
| `attic-user` | <p>Local server alias used by <code>attic login</code></p> | `false` | `primordial` |
| `attic-url` | <p>Pull URL (Cloudflare-proxied; NARs are edge-cached)</p> | `false` | `https://attic.primordial.atomi.cloud` |
| `attic-push-url` | <p>Push URL (DNS-only, bypasses the Cloudflare 100MB request-body limit that 413s large NAR uploads)</p> | `false` | `https://attic-direct.primordial.atomi.cloud` |
| `attic-priority` | <p>Substituter priority of attic (lower wins; cache.nixos.org is 40). Empty: 35 on Linux, 45 on macOS (behind cache.nixos.org: attic's cold edge serves the big darwin NARs slowly).</p> | `false` | `""` |
| `attic-public-key` | <p>Public key for attic</p> | `false` | `primordial:puK/sRe9wgfcreXNCR+rym2gwLuICwIWyAwTSG9ctkU=` |
| `attic-cache` | <p>Attic cache name</p> | `false` | `primordial` |
| `attic-token` | <p>Token for attic</p> | `false` | `""` |
<!-- action-docs-inputs -->

<!-- action-docs-outputs -->

<!-- action-docs-outputs -->

<!-- action-docs-runs -->
## Runs

This action is a `composite` action.
<!-- action-docs-runs -->

<!-- prettier-ignore-end -->

## GitHub-hosted Linux: reuse the checkout, optional dev shell cache

### One checkout, not two

If the workflow already ran `actions/checkout` (HEAD is `GITHUB_SHA`), the action reuses it instead of
checking out a second time. `fetch-depth: 0` on a shallow checkout deepens it in place
(`git fetch --unshallow --tags --prune`). Any other state falls back to the normal checkout.

### `ghcache: 'true'`: keep fetched flake inputs in GitHub's cache (opt-in)

Measured on GitHub-hosted `ubuntu-24.04`, median of 3 warm runs (`nix develop .#ci`, first call of the job):

| repository | no cache | `sources` | `sources prefetch` |
| --- | --- | --- | --- |
| sulfone.lite, first `nix develop` | 52 s | 29 s | 18 s |
| sulfone.lite, whole job | 79 s | 75 s | 74 s |
| alcohol.zinc (dotnet), first `nix develop` | 71 s | 58 s | 80 s |
| alcohol.zinc (dotnet), whole job | 94 s | 89 s | 103 s |

The first `nix develop` gets shorter, the whole job barely does: restoring the cache costs about as
much as it saves (GitHub's cache restores at ~100 MB/s, the same as the binary caches). Caching the
whole closure as one file (`closure`) is slower still (alcohol.zinc: 157 s). So it is **off by default**;
turn it on for a repository only after measuring it there.

What it does when on:

- Key: exact only, no `restore-keys`. It hashes `flake.nix`, `flake.lock`, the whole `nix/` folder,
  `DURIAN_SHELL_PATHS`, the Nix version, the system and the parts.
- Written only by the default branch (or `ghcache-writer-ref`), and only when the key is new
  (`actions/cache` saves in its post step only on a miss). Every other ref, including pull requests from
  forks, only restores, so a pull request can never write what the default branch reads.
- Nothing secret goes in: only store paths of flake inputs and a path list. The files are scanned for
  token and key shapes before saving; a hit drops the cache.
- A missing, partial or broken cache prints one `[ghcache]` line and the job goes on with normal loading.
- `ghcache-parts`: `sources` (flake inputs as store paths), `prefetch` (the shell's store paths are
  fetched from the binary caches in the background at job start), `closure` (all of them as one file),
  `shell` (durian-shell's saved script plus a `nix` in front of the real one).
- `ghcache-shells` (default `.#ci`): the shell to store on the first run of a new key on the default branch.
- Size: a few hundred MB per key (`sources`); the `closure` part is 1.5 GB per key against the 10 GB per
  repository limit of GitHub's cache.

## Faster warm jobs on Namespace Linux

These opt-out / opt-in knobs cut the fixed per-job cost and keep a shared cache volume healthy. Defaults keep every existing caller
working.

**Upgrading from v3 to v4 (breaking changes).** Change `@v3` to `@v4`, then:

`v3.11.0` carries these v4 changes by mistake (it was cut as a minor release). Use `@v4` for them, or pin `@v3.10.0` to stay on v3.

1. **Delete the removed `with:` lines**: the store-GC inputs and the cache-size input (their exact names are in the v4.0.0 BREAKING CHANGES list in `Changelog.md`). A caller that relied on the store GC must run its own `nix store gc` step. The kept dev shells stay GC roots, so such a step keeps them.
2. **`devshell-cache` is now `'true'` by default.** Callers that want plain `nix develop` set `devshell-cache: 'false'`. A repo keeping it on asserts its dev shell depends only on `flake.nix`, `flake.lock` and `nix/**` (plus `DURIAN_SHELL_PATHS`). `checkout` and `github-slug` already defaulted to `'true'`; their `with:` lines can go too when they say `'true'`.
3. **`DURIAN_SHELL_KEEP` defaults to 64** (was 100). Set the variable to keep a different number.
4. **Renamed variables** (only matters if a workflow or script set or read them): `DURIAN_NIX_STATE_DIR`, `DURIAN_NIX_ETC_DIR`, `DURIAN_NIX_BIN_DIR` (the warm-bootstrap test overrides) and `DURIAN_NIX_IMAGE_ATTACHED` (exported by the macOS attach step) replace their old `ATOMI`-prefixed names; the old names are not read.
5. **`atomi-develop` is gone.** Call `durian-shell` and set `DURIAN_SHELL_*`.
6. **Warm bootstrap folder renamed** (`/nix/durian-bootstrap` replaces the old `atomi`-named folder): the first job on each cache volume after the upgrade runs the Determinate installer once and writes the new folder.
7. **Size warnings read the real volume size** (the filesystem mounted at `/nix`), so no size input is needed. `store-guard` and `idle-commit-notice-minutes` are unchanged.

On Namespace Linux runners the earlier v3 changes still apply: the Determinate installer is not run when the persisted `/nix` is valid (`warm-bootstrap`, default `'true'`; opt out with `'false'`), and `store-guard` (default `'true'`) warns at 85% and over the volume size and adds an end-of-job notice for jobs that changed nothing; it never fails a job and never deletes anything. Cached dev shells live in a per-repository folder (`devshell-scope`). macOS and GitHub-hosted runners are unaffected by the Linux-only parts.
runners are unaffected.

### Warm Nix bootstrap (automatic, `warm-bootstrap: 'true'`)

On a Namespace Linux runner the cache volume persists `/nix` (the store, the db and the
installer's receipt) but the VM is fresh, so everything the Determinate installer puts
_outside_ `/nix` is gone. Re-running the installer to recreate it costs ~6 s. Instead:

1. The **first** job (no snapshot yet) runs the installer as before and then snapshots what the
   installer wrote outside `/nix` (`/usr/local/bin/determinate-nixd`, `/etc/nix/nix.conf`) into
   `/nix/durian-bootstrap` on the volume.
2. Later jobs verify the persisted store (snapshot present and younger than
   `warm-max-age-days`, `nix` runs, store db passes `PRAGMA quick_check`, nothing pre-installed in
   the image), then recreate the build users, `/etc/nix/nix.conf` + `nix.custom.conf` (same computed
   config the installer receives: substituters, keys, `lazy-trees`, `trusted-users`, `access-tokens`,
   provenance tags), start `determinate-nixd daemon` directly (no systemd on these runners) and
   export `PATH`. ~0.4 s.
3. Any failure rolls back what it wrote and falls through to the installer steps. A snapshot older
   than `warm-max-age-days` (default 7) is also refreshed by the installer so the Determinate Nix
   version keeps following the installer's `stable`.

It is the same Determinate Nix, the same `nix.conf`, the same daemon as an installer run.

### `github-slug: 'false'`

The action exports the `GITHUB_*_SLUG` / `GITHUB_*_SHORT` variables that release/tagging jobs use
(the same names and values as `rlespinasse/github-slug-action` v5, written by a plain bash step; the
test workflow diffs the two on every push). Plain test jobs can turn it off.

### `fetch-depth` and `deepen`: skip history nobody reads

Both defaults keep today's behaviour (full history, all tags). Test and build jobs that never read
history can opt out:

- Linux: `fetch-depth: '1'` (default `'0'`: every branch and tag).
- macOS: `deepen: 'false'` (default `'true'`: after the shallow checkout, fetch the full history
  of the current ref plus tags, about 0.4-1.2 s).

Nix needs `revCount` only when a flake reads it from `self`; keep the defaults for those jobs and for
release/tagging jobs.

### `durian-shell`: `nix develop -c` without re-evaluating

The action puts `durian-shell` on `PATH`:

```yaml
- uses: AtomiCloud/actions.setup-nix@v4
- run: durian-shell .#ci -c ./scripts/ci/test.sh unit
```

`nix develop` re-evaluates the flake on every commit (the eval cache is keyed on the source tree)
and looks up `nixpkgs#bashInteractive` through the registry. `durian-shell` runs
`nix print-dev-env` (the script `nix develop` itself sources) once per key and stores it under
`/nix/durian-shell` on the cache volume; on a hit it sources it directly: same environment, same
`shellHook`, no evaluation (`NIX_GCROOT` included; verified byte-for-byte against `nix develop -c env`).

- **Contract (`devshell-cache`, ON by default since v4; set `'false'` to turn it off):** the input exports
  `DURIAN_SHELL_CACHE=1`, only on Namespace Linux (persisted `/nix`) and Namespace macOS with the store image attached. Leaving it at its default (omitting it) means a repo **asserts
  that its dev shell depends only on `flake.nix`, `flake.lock`, `nix/**` and anything listed in
  `DURIAN_SHELL_PATHS`**, the same contract as any `hashFiles(...)` cache key. Otherwise (on every
  other runner, with `devshell-cache: 'false'`, and for anything the wrapper does not fully understand) it runs plain `nix develop "$@"`.
- **Key:** nix version, architecture, effective `system`/`extra-platforms`/`NIX_CONFIG`/`NIX_PATH`, the
  installable, the flake directory, the caller's cwd and, for `flake.nix`, `flake.lock`, `nix/**` and
  `DURIAN_SHELL_PATHS` (which extends, never replaces, those): file contents (symlinks followed) plus
  every entry's type, mode and link target (so adding a directory entry or `chmod +x` changes it).
- **Safety net, not a proof:** on a miss the wrapper also evaluates the same flake from a throw-away
  copy that differs in everything the key does not cover (a new commit: rev, revCount, lastModified,
  source path; and every tracked file outside the declared inputs, repo-relative so sub-directory
  flakes are handled). If the envs differ (`self`, `src = ./.`, `self.shortRev`, a `readFile` of an
  undeclared file ...) the env is never cached (a `.nocache` marker skips the attempt next time).
  This catches accidental violations of the contract but cannot prove independence (e.g. arithmetic on
  `self.revCount` that happens to agree for the probe), which is why the contract is explicit (set `devshell-cache: 'false'` to opt out) and
  `DURIAN_SHELL_VERIFY=1` exists. `__structuredAttrs` envs, non-git flakes and anything the key
  cannot hash are never cached either. A cached env whose store paths are no longer in the store is a
  miss.
- **Same semantics as `nix develop -c`:** the generated script is sourced, then the command is
  `exec`ed unconditionally with its argv untouched (a `shellHook` that ends with a failing command does
  not skip the command; exit codes pass through). `DURIAN_SHELL_VERIFY=1` additionally evaluates fresh on
  a hit and fails if the two differ; `DURIAN_SHELL_CACHE=0` bypasses.
- **One file, no action paths:** `bin/durian-shell` reads only its arguments, the
  `DURIAN_SHELL_*` variables and the flake (it needs bash, nix, GNU coreutils/findutils/sed/grep and
  git), so it can be used outside this action, e.g. `nix develop` replaced by `durian-shell` in a
  Taskfile.

#### Renamed from `atomi-develop` (v3.7.0)

`durian-shell` is the only name (v3.8.0 renamed it; the deprecated `atomi-develop` shim and its old-prefix variables were removed in v4). Set `DURIAN_SHELL_CACHE` / `_DIR` / `_PATHS` / `_VERIFY` / `_KEEP`; the log prefix is `[durian-shell]` and the cache folder `/nix/durian-shell`. A leftover `/nix/atomi-devenv` directory is never read; it stays on the volume until the volume is reset.

### `devshell-prewarm`: keep every shell cached across parallel jobs

Parallel jobs fork the cache volume and Namespace keeps the last successful job's copy
(last-writer-wins). With plain `devshell-cache`, each job stores only the shell it runs, so a shell
used by few jobs (say `.#cd` for Docker and Helm next to four `.#ci` jobs) is regularly dropped and
re-evaluated. List every shell the workflow uses, written exactly as the jobs pass it to
`durian-shell`:

```yaml
- uses: AtomiCloud/actions.setup-nix@v4
  with:
    devshell-cache: 'true'
    devshell-prewarm: '.#ci .#cd'
- run: durian-shell .#cd -c ./scripts/ci/docker.sh
```

Every job then runs `durian-shell --warm .#ci .#cd` right after setup: a cached shell costs one key
check (~0.2 s), a missing one is evaluated and stored (its closure is realised too), so whichever
job's volume wins holds all listed shells. Nothing runs inside the shells, a shell that cannot be
cached is skipped, and the step never fails the job. The pass keeps at least one cached env per
listed shell, raising `DURIAN_SHELL_KEEP` (default 64) for itself when the list is longer. With
`devshell-cache: 'false'` (and off Namespace Linux) the step does not run.

### `flakehub-login: 'false'`

When a job has `id-token: write`, the Determinate installer action and the warm bootstrap both run
`determinate-nixd login github-action`, which exchanges the job's GitHub OIDC token for a FlakeHub
token. For a repository whose organisation has no FlakeHub access, FlakeHub answers 401 and the login
retries for ~10-30 s before giving up (the job continues). Set `flakehub-login: 'false'` to skip it on
the warm-bootstrap path. The installer action has no such switch and still logs in whenever the job
has OIDC (GitHub injects the token variables into every JavaScript action step, so they cannot be
blanked from here): the real fix is to grant `id-token: write` only to jobs that use it.

### Sharing one cache tag safely: `devshell-scope`, `store-guard`

Every job (in any repository) that carries the same `nscloud-cache-tag-*` label shares one volume,
and Namespace commits each successful job's copy of it, last write wins. Only `runs-on` labels can
stop a job from committing (`nscloud-cache-exp-do-not-commit`, `nscloud-cache-allow-commit-from-<branch>`);
an action cannot. What the action does to keep a shared tag usable:

- **`devshell-scope` (default: the repository).** `durian-shell` keeps each repository's envs in its own
  folder (`/nix/durian-shell/<owner>-<repo>-<hash>/`, the hash keeps scopes that slug alike apart) and its keep-newest limit (`DURIAN_SHELL_KEEP`, default 64; `0` or `off` never prunes)
  counts per folder. An env file is about 80 KB, so 64 of them are about 5 MB per repository (pruning an
  env never frees store paths by itself). Before, one flat folder held every repository's envs, so with more than 8 shells
  on a tag each repository's miss pruned another repository's envs. Set `devshell-scope: ''` for the
  old flat folder.
- **Kept envs are GC roots.** Each stored env registers two indirect GC roots next to it
  (`<key>.root` -> its `NIX_GCROOT`, `<key>.bash.root` -> the bash it runs with); pruning an env
  removes them. The action never runs a store GC (v4 removed it), but if a caller runs `nix store gc`
  on the volume, every kept env pins its closure: a GC keeps everything a kept env needs and frees the
  rest. Envs from old `flake.lock`s stay pinned until KEEP prunes them (envs of one lock share almost all
  paths). **Nothing on this volume shrinks `/nix` by itself**: a caller that needs space back runs its
  own `nix store gc` step.
- **Size warnings (`store-guard`).** At 85% of the volume a warning, and over it an error
  annotation (the job still passes): Namespace still commits an over-size generation but will not
  clone it, so the next job on the tag starts from an EMPTY volume (full install and store download).
  The size is read from the machine: the filesystem mounted at `/nix` (the cache volume), so it follows
  the job's `nscloud-cache-size-<n>gb` label and there is no input to keep in step. When `/nix` is not a
  volume of its own (GitHub-hosted, self-hosted), the size is unknown and the warning is skipped.
- **Idle-commit notice.** At the end of a successful job that changed nothing in `/nix` (no store path
  added or removed, no dev shell stored), a notice says its older copy will still be committed over
  what other jobs wrote meanwhile and names `nscloud-cache-exp-do-not-commit`. Use
  `idle-commit-notice-minutes` to only flag long jobs (their copies are the oldest), or `off`.
  Jobs that carry the tag but do not run this action are invisible to it: give them no tag, or the
  do-not-commit label.

```yaml
- uses: AtomiCloud/actions.setup-nix@v4
  with:
    idle-commit-notice-minutes: '10' # only flag jobs that ran 10 minutes or more
```
