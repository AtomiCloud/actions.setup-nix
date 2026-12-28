## [4.0.1](https://github.com/AtomiCloud/actions.setup-nix/compare/v4.0.0...v4.0.1) (2026-12-28)


### 🐛 Bug Fixes 🐛

* **action:** leave an endpoint of the caller where it was set ([e17265d](https://github.com/AtomiCloud/actions.setup-nix/commit/e17265d2e6fa93aaa43ef677316b3a813f982a2f))
* **action:** switch the crash reporter of Nix off ([#43](https://github.com/AtomiCloud/actions.setup-nix/issues/43)) ([f81bcc6](https://github.com/AtomiCloud/actions.setup-nix/commit/f81bcc61ef81db010f263fac5ac2091cb2e325ae))
* **action:** switch the crash reporter of Nix off ([a1d7cfd](https://github.com/AtomiCloud/actions.setup-nix/commit/a1d7cfd5a92f845653f58aa1e5c7964d66e5fc5f))

## [4.0.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.11.0...v4.0.0) (2026-11-15)


### ⚠ BREAKING CHANGES

* **breaking:** list in its footer, so the releaser cuts **4.0.0**,
writes the list into `Changelog.md` and moves `v4`.
- README: one line saying `v3.11.0` holds the v4 changes by mistake (use
`@v4`, or pin `@v3.10.0`).
- No code change.

Moving the `v3` tag back to v3.10.0 is a separate step that waits for
the owner.

https://claude.ai/code/session_012quaZ4kJLKBhnSHRN44nm8

<!-- codesmith:footer -->
* **breaking:** the store GC is removed: inputs store-gc-at-percent and
store-gc-target-percent are gone; run your own nix store gc step.
The cache-size-gb input is gone; size warnings read the real volume size.
devshell-cache defaults to 'true' (was 'false').
DURIAN_SHELL_KEEP defaults to 64 (was 100).
ATOMI_NIX_STATE_DIR, ATOMI_NIX_ETC_DIR, ATOMI_NIX_BIN_DIR and
ATOMI_NIX_IMAGE_ATTACHED are renamed DURIAN_NIX_*.
The bin/atomi-develop shim (ATOMI_DEVENV_*) is removed.
The warm bootstrap folder is /nix/durian-bootstrap (was atomi-bootstrap).

### ✨ Features ✨

* **breaking:** release the v4 changes as 4.0.0 ([#35](https://github.com/AtomiCloud/actions.setup-nix/issues/35)) ([e70bd69](https://github.com/AtomiCloud/actions.setup-nix/commit/e70bd6910337a6cfeda6c9592320cd6fcb885d87)), closes [#34](https://github.com/AtomiCloud/actions.setup-nix/issues/34) [#34](https://github.com/AtomiCloud/actions.setup-nix/issues/34)
* **breaking:** release the v4 changes as 4.0.0 ([290087b](https://github.com/AtomiCloud/actions.setup-nix/commit/290087b442353bf6bb0264034c9aa90377594fd8)), closes [#34](https://github.com/AtomiCloud/actions.setup-nix/issues/34)

## [3.11.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.10.0...v3.11.0) (2026-11-15)


### ⚠ BREAKING CHANGES

* see the table above.



https://claude.ai/code/session_012quaZ4kJLKBhnSHRN44nm8


<!-- This is an auto-generated comment: release notes by coderabbit.ai
-->

<!-- coderabbit-ai-generated:v1 -->

## Summary by CodeRabbit

* **New Features**
* Dev-shell caching is enabled by default. Cache retention now defaults
to 64 shell environments.
* Store-usage checks report usage against the mounted filesystem’s size,
with warnings starting at 85%; automatic garbage collection is no longer
performed.
* **Changes**
* Nix configuration overrides and image-attachment settings now use
`DURIAN_*` environment variable names.
* Removed the deprecated `atomi-develop` compatibility command and
store-guard cache-size and GC controls.
* **Documentation**
* Updated setup examples and upgrade guidance for v4, including revised
defaults and configuration changes.

<!-- end of auto-generated comment: release notes by coderabbit.ai -->
* the store GC is removed: inputs store-gc-at-percent,
store-gc-target-percent and cache-size-gb no longer exist (delete them from
`with:`); a caller that needs a GC runs its own `nix store gc` step.
The store guard keeps its size warning (85% warning, error over the size) but
reads the size of the volume mounted at /nix; store-guard and
idle-commit-notice-minutes stay.
/nix/atomi-bootstrap is renamed /nix/durian-bootstrap (the first job per cache
volume runs the installer once). Internal names atomi-store-guard.state,
.atomi-nix-cache-push, atomi-nix-daemon.log and __ATOMI_NIXCONF__ become
durian-*. A test asserts the default of 64 kept shells.
* devshell-cache defaults to 'true' (was 'false').
DURIAN_SHELL_KEEP defaults to 64 (was 100).
ATOMI_NIX_STATE_DIR, ATOMI_NIX_ETC_DIR, ATOMI_NIX_BIN_DIR and
ATOMI_NIX_IMAGE_ATTACHED are renamed DURIAN_NIX_*.
The deprecated bin/atomi-develop shim (ATOMI_DEVENV_*) is removed.

### 🐛 Bug Fixes 🐛

* pin the store guard hook to the v4 commit ([8f77a04](https://github.com/AtomiCloud/actions.setup-nix/commit/8f77a0438aef0acd67b4329ae3c37cb50dffed37))


### ✨ Features ✨

* KEEP 64, devshell-cache on, ATOMI_NIX_* to DURIAN_NIX_* ([908b112](https://github.com/AtomiCloud/actions.setup-nix/commit/908b11226f9375487189ea5300e8f2b83b4e328a))
* remove store GC and cache-size input, read real volume size ([11719dd](https://github.com/AtomiCloud/actions.setup-nix/commit/11719dd7422357488272a5e2c5ac80eba82de832))
* v4 (store GC and cache-size-gb removed, DURIAN_* names, keep 64, devshell-cache on) ([#34](https://github.com/AtomiCloud/actions.setup-nix/issues/34)) ([17e0679](https://github.com/AtomiCloud/actions.setup-nix/commit/17e0679d7d539bb5b2564b39034ec6a8c7ab23cd))


### 📝 Documentation Updates 📝

* devshell-cache is on by default in the cache contract section ([f912449](https://github.com/AtomiCloud/actions.setup-nix/commit/f9124492de8cfad67903be43453371c22c2e6de8))

## [3.10.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.9.1...v3.10.0) (2026-11-14)


### 🐛 Bug Fixes 🐛

* durian-shell --warm removes its private env copy ([0404434](https://github.com/AtomiCloud/actions.setup-nix/commit/040443467300c26892efdcfd7d928ad40bfbcec1))
* durian-shell hashes with shasum where sha256sum is missing ([3717958](https://github.com/AtomiCloud/actions.setup-nix/commit/371795801c6ec32e03e380d6aab197a39ef095e4))
* durian-shell reads the cached env once, portable find and sed ([49f87bc](https://github.com/AtomiCloud/actions.setup-nix/commit/49f87bc053bc977f271dfaf9e2bf94e6967d3e5e))
* durian-shell verify failures remove the private env copy ([7d94ae9](https://github.com/AtomiCloud/actions.setup-nix/commit/7d94ae95506aedbb457bfaa653c70cd12bedb909))
* macOS build-user setup fails loudly when a dscl call fails ([dc2b17b](https://github.com/AtomiCloud/actions.setup-nix/commit/dc2b17b2d7fda3bc6930a0e38b280aae1496540d))
* slug step abbreviates short SHAs with git when the object exists ([7dca1e2](https://github.com/AtomiCloud/actions.setup-nix/commit/7dca1e2bcd4af33cf102776935c7589462859c1a))


### ✨ Features ✨

* allow devshell-cache on Namespace macOS with the store image ([f7f17f6](https://github.com/AtomiCloud/actions.setup-nix/commit/f7f17f6b6541d91e1bf2bb2cbcdc3546b3d58d8c))
* attic behind nixos cache on macOS, durian-shell skips placeholders ([f06276a](https://github.com/AtomiCloud/actions.setup-nix/commit/f06276ad8f1c2dcea27e94e79fae054ff7b9dbfc))
* export the GitHub slug variables from plain bash ([964160d](https://github.com/AtomiCloud/actions.setup-nix/commit/964160dd3bed9bb7b63c8e7cc0050c237b4594c8))
* faster macOS warm start (daemon poll, build users, chown) ([0c55758](https://github.com/AtomiCloud/actions.setup-nix/commit/0c55758acd8e397a953df6c1cac0f9e1a6902d90))
* faster start-up (macOS attic priority, durian-shell fixes, faster warm start) ([#31](https://github.com/AtomiCloud/actions.setup-nix/issues/31)) ([f9b9db8](https://github.com/AtomiCloud/actions.setup-nix/commit/f9b9db83d21f1fe7e95dbd007f98d10868fbcc83))
* fetch-depth and deepen inputs (defaults keep today's behaviour) ([e2f8396](https://github.com/AtomiCloud/actions.setup-nix/commit/e2f83967824beb4ef511c22d58a9dd13cd5a4cc2))


### 📝 Documentation Updates 📝

* inputs table for fetch-depth, deepen, github-slug, devshell-cache ([7bc5e8e](https://github.com/AtomiCloud/actions.setup-nix/commit/7bc5e8ea885414aedaf8a112f3af24a13902f28a))

## [3.9.1](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.9.0...v3.9.1) (2026-11-14)


### 🐛 Bug Fixes 🐛

* pin the hook to a commit, test it against checkouts and errors ([6bb05ce](https://github.com/AtomiCloud/actions.setup-nix/commit/6bb05ce010eae648bc10dabed36585e09b31c2bc))
* store guard post hook survives a later checkout ([f8aff7b](https://github.com/AtomiCloud/actions.setup-nix/commit/f8aff7b07400c47bc18397a46eda40f90174e5aa))
* store guard post hook survives a later checkout (v3.9.0 regression) ([#30](https://github.com/AtomiCloud/actions.setup-nix/issues/30)) ([6d925ab](https://github.com/AtomiCloud/actions.setup-nix/commit/6d925abfbcb27eaa93ae82ac74cf448a4a6003ad))

## [3.9.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.8.0...v3.9.0) (2026-11-14)


### 🐛 Bug Fixes 🐛

* scope hash, decimal inputs, fingerprint (review comments) ([f370eaa](https://github.com/AtomiCloud/actions.setup-nix/commit/f370eaa230217562951a59bc38dd034b25035fd2))


### ✨ Features ✨

* keep 100 dev shells per scope by default, 0 or off never prunes ([9e1675d](https://github.com/AtomiCloud/actions.setup-nix/commit/9e1675d7ca7961850d5d225f194bf8be2e36c6e4))
* keep a shared cache tag safe (per-repo scopes, GC roots, store guard) ([#29](https://github.com/AtomiCloud/actions.setup-nix/issues/29)) ([5e261d3](https://github.com/AtomiCloud/actions.setup-nix/commit/5e261d31ca547282f7ca043f4fe2f95e4c44fcb0))
* keep a shared cache tag safe (scopes, GC roots, store guard) ([608f258](https://github.com/AtomiCloud/actions.setup-nix/commit/608f2588a1a4235a24137cecfa62bb7a80210b29))

## [3.8.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.7.0...v3.8.0) (2026-11-14)


### 🐛 Bug Fixes 🐛

* a warm-only call that falls through runs nothing (review comments) ([f652d3a](https://github.com/AtomiCloud/actions.setup-nix/commit/f652d3a0153a92d75cad1d972decf2b104bbdfa2))
* warm pass keeps every listed shell (review comments) ([6044b68](https://github.com/AtomiCloud/actions.setup-nix/commit/6044b68234e72fcefd244cc89c2d59f13b759f2e))


### ✨ Features ✨

* devshell-prewarm and flakehub-login inputs ([253bd8e](https://github.com/AtomiCloud/actions.setup-nix/commit/253bd8e12c83101d558c714af6690f39f62812f2))
* durian-shell (was atomi-develop), devshell-prewarm and flakehub-login ([#28](https://github.com/AtomiCloud/actions.setup-nix/issues/28)) ([2ad0e87](https://github.com/AtomiCloud/actions.setup-nix/commit/2ad0e879283dad6db2c230273cbc7e89332823e3))
* durian-shell replaces atomi-develop, old name kept as a shim ([e8d9ede](https://github.com/AtomiCloud/actions.setup-nix/commit/e8d9edede36b61d20f746d11b71eb81a3325ee55))


### 📝 Documentation Updates 📝

* devshell-prewarm and flakehub-login ([b325bf6](https://github.com/AtomiCloud/actions.setup-nix/commit/b325bf672d2d5a621fa21b256f96be4633fd3ea4))

## [3.7.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.6.0...v3.7.0) (2026-11-13)


### 🐛 Bug Fixes 🐛

* access token for the job's server host; bound the daemon readiness probe (review comments) ([c9f43a2](https://github.com/AtomiCloud/actions.setup-nix/commit/c9f43a27934a814d782fc7c973c3339f2b6fb29c))
* atomi-develop passes the command as shell-escaped literals ([41045fa](https://github.com/AtomiCloud/actions.setup-nix/commit/41045fafc9f1f452e76b9d1b318cef65778231e9))
* atomi-develop proves a dev env is independent of the flake source by probing a perturbed copy ([5b77d32](https://github.com/AtomiCloud/actions.setup-nix/commit/5b77d32d2e876ca490d05cf70c85071349ef8c4f))
* atomi-develop uses nix develop's bashInteractive, keys git tracking, keeps caller fds; exact rollback and validated age ([2148695](https://github.com/AtomiCloud/actions.setup-nix/commit/21486954efec9db7a369b4302278ddebe56ea73e))
* bash from the flake's locked nixpkgs, seedless shells uncached, dangling-symlink gating, per-call verify temp files ([ae87e21](https://github.com/AtomiCloud/actions.setup-nix/commit/ae87e21bed6af087c83c27fdc07050e239833cfd))
* cached run uses a nix-shell.* script under TMPDIR that removes itself; fallbacks close descriptors; trap cleans interrupted runs ([bd77067](https://github.com/AtomiCloud/actions.setup-nix/commit/bd7706786b401ed5cfad6762cef862359c5625e5))
* children get the caller's exported SHELLOPTS back (no leaked nounset/pipefail) ([6b67ea2](https://github.com/AtomiCloud/actions.setup-nix/commit/6b67ea2a3908a036f8bafa239543ef3283e3abac))
* children start from the caller's exact environment snapshot (env -i), nothing the wrapper assigns or exports leaks ([a13a37a](https://github.com/AtomiCloud/actions.setup-nix/commit/a13a37aeef76565cdcb81f0cf4e01e7faf6f79c3))
* devshell-cache is an explicit per-repo contract; key, probe, pruning and nixbld checks tightened ([f58a330](https://github.com/AtomiCloud/actions.setup-nix/commit/f58a330fbf8d683decc5cf3c62ce6e2caf710b4c))
* express the pristine checks as plain ifs (shellcheck SC2015) ([1729120](https://github.com/AtomiCloud/actions.setup-nix/commit/172912070f477698100926281a3bcfccfff0fc97))
* fail closed in atomi-develop, run warm bootstrap steps under real errexit ([1560bd1](https://github.com/AtomiCloud/actions.setup-nix/commit/1560bd1b0932ecbb56f0b80229a897fecf67a2e8))
* pass-through before any bash feature (old bash, cache off); children launched with exec -c env -i (no ARG_MAX doubling) ([ec3eecb](https://github.com/AtomiCloud/actions.setup-nix/commit/ec3eecb86ae2de8beace5c70113e1d3f5e2f9575))
* pin the cached env by descriptor before validating/verifying; registry-sourced bash entries expire ([1389c47](https://github.com/AtomiCloud/actions.setup-nix/commit/1389c47269bcc8362ea973126cf44c393febaa98))
* run the cached env as a plain foreground child (no async signal/rc races), temp file removed on exit ([c4e50ed](https://github.com/AtomiCloud/actions.setup-nix/commit/c4e50ed24f3754c8d6a45f835aa77ee8e64d89be))
* run the cached env as a standalone script like nix develop (top-level return); document default changes ([93294d3](https://github.com/AtomiCloud/actions.setup-nix/commit/93294d330e5b32a0dd94c5069adbe2043f532a54))
* run the cached env as a supervised child like nix develop (script stays readable, signals forwarded, temp file always removed) ([6720171](https://github.com/AtomiCloud/actions.setup-nix/commit/6720171dd8d29c202fa69892d3ca33b39c039e10))


### ✨ Features ✨

* atomi-develop caches the evaluated dev shell ([311c657](https://github.com/AtomiCloud/actions.setup-nix/commit/311c6571b1678dffd4d7e2bc31f548d1bdc1d67a))
* warm Nix bootstrap on Namespace Linux and optional github-slug ([dc86c24](https://github.com/AtomiCloud/actions.setup-nix/commit/dc86c2477b43c02d407dc4836f65376976192952))
* warm Nix bootstrap on Namespace Linux, optional github-slug, cached dev shell ([#27](https://github.com/AtomiCloud/actions.setup-nix/issues/27)) ([ba609e7](https://github.com/AtomiCloud/actions.setup-nix/commit/ba609e73767933405f965366b1bb877095456e0b))

## [3.6.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.5.0...v3.6.0) (2026-07-11)


### 🐛 Bug Fixes 🐛

* bootstrap nix from image instead of running the installer ([bd3c104](https://github.com/AtomiCloud/actions.setup-nix/commit/bd3c104ac3a028e9153a848c449a165e28641ce5))
* distinguish image mount from installer volume in post hook ([e6d8103](https://github.com/AtomiCloud/actions.setup-nix/commit/e6d81032013dca4e4183b14f0cf45aee1d5964f3))
* preserve hardlinks in image copy, poison-marker unclean detaches ([8bb2abf](https://github.com/AtomiCloud/actions.setup-nix/commit/8bb2abf85f61ff17bb41860065a72d92e28c99a4))


### ✨ Features ✨

* sparse-image store fast path on macOS ([f8d3b9b](https://github.com/AtomiCloud/actions.setup-nix/commit/f8d3b9b5100da0b71541a7cf25fd433e4802e82f))
* sparse-image store fast path on macOS ([#25](https://github.com/AtomiCloud/actions.setup-nix/issues/25)) ([f0a97ca](https://github.com/AtomiCloud/actions.setup-nix/commit/f0a97ca14b881e265afac2481b10018221099710)), closes [#18](https://github.com/AtomiCloud/actions.setup-nix/issues/18)

## [3.5.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.4.1...v3.5.0) (2026-07-11)


### ✨ Features ✨

* enable attic reads by default ([e9df216](https://github.com/AtomiCloud/actions.setup-nix/commit/e9df2163e81177509f00a377d3529df4bff848fa))
* enable attic reads by default ([#24](https://github.com/AtomiCloud/actions.setup-nix/issues/24)) ([e4e8b42](https://github.com/AtomiCloud/actions.setup-nix/commit/e4e8b422deccba48a329ddb1b3d0149eaef2ae33))

## [3.4.1](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.4.0...v3.4.1) (2026-07-11)


### 🐛 Bug Fixes 🐛

* prioritize attic ahead of cache.nixos.org ([8a10d16](https://github.com/AtomiCloud/actions.setup-nix/commit/8a10d167b8693eed7c82165925ac9d81931a303e))
* prioritize attic ahead of cache.nixos.org ([#23](https://github.com/AtomiCloud/actions.setup-nix/issues/23)) ([e44ab9d](https://github.com/AtomiCloud/actions.setup-nix/commit/e44ab9d8f2c6731d653f25b871b442a92768cba7))

## [3.4.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.3.2...v3.4.0) (2026-07-11)


### ✨ Features ✨

* point attic at primordial, split push/pull endpoints ([4447d2b](https://github.com/AtomiCloud/actions.setup-nix/commit/4447d2bfbb2489c7a5f73dcd10aa2acaa0bdac90))
* point attic at primordial, split push/pull endpoints ([#22](https://github.com/AtomiCloud/actions.setup-nix/issues/22)) ([e36e401](https://github.com/AtomiCloud/actions.setup-nix/commit/e36e401b2619440f5f1f64c1caee04bb45ba6aa1))

## [3.3.2](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.3.1...v3.3.2) (2026-07-08)


### 🐛 Bug Fixes 🐛

* drop reftable (breaks nix/libgit2), single-ref checkout on macOS ([0d81850](https://github.com/AtomiCloud/actions.setup-nix/commit/0d818502f5bc061f3d8f2b39f2594bdd32e5a433))
* drop reftable (breaks nix/libgit2), single-ref checkout on macOS ([#21](https://github.com/AtomiCloud/actions.setup-nix/issues/21)) ([73f30fb](https://github.com/AtomiCloud/actions.setup-nix/commit/73f30fb43f18dcdac02c7ed6e9b9244e7d8b4418))

## [3.3.1](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.3.0...v3.3.1) (2026-07-08)


### 🐛 Bug Fixes 🐛

* reftable via GIT_DEFAULT_REF_FORMAT, not pre-init ([a706bd6](https://github.com/AtomiCloud/actions.setup-nix/commit/a706bd6ce88e35c6860cd6a8d14c15f0f6510cd3))
* reftable via GIT_DEFAULT_REF_FORMAT, not pre-init ([#20](https://github.com/AtomiCloud/actions.setup-nix/issues/20)) ([e4ada30](https://github.com/AtomiCloud/actions.setup-nix/commit/e4ada300891006474e6ab68a9e0d0ed1d9909f5f)), closes [#17](https://github.com/AtomiCloud/actions.setup-nix/issues/17)

## [3.3.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.2.0...v3.3.0) (2026-07-08)


### 🐛 Bug Fixes 🐛

* dogfood local action in own CI workflows ([d045714](https://github.com/AtomiCloud/actions.setup-nix/commit/d045714064135c122c963167bd1192fe4b0aae36))
* dogfood local action in own CI workflows ([#19](https://github.com/AtomiCloud/actions.setup-nix/issues/19)) ([a29b828](https://github.com/AtomiCloud/actions.setup-nix/commit/a29b82843b84d1ced3a0e66b72ab04b45751fdc8)), closes [Post-#18](https://github.com/AtomiCloud/Post-/issues/18) [#18](https://github.com/AtomiCloud/actions.setup-nix/issues/18)


### ✨ Features ✨

* determinate installer everywhere, lazy-trees on linux ([5345eac](https://github.com/AtomiCloud/actions.setup-nix/commit/5345eacd46dac949dad5a7d714d7a70638d0664f))
* determinate installer everywhere, lazy-trees on linux ([#18](https://github.com/AtomiCloud/actions.setup-nix/issues/18)) ([416b134](https://github.com/AtomiCloud/actions.setup-nix/commit/416b13429139912df1c66aa41956c0fdde9d9507)), closes [#17](https://github.com/AtomiCloud/actions.setup-nix/issues/17)

## [3.2.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.1.2...v3.2.0) (2026-07-08)


### 🐛 Bug Fixes 🐛

* set origin remote in reftable pre-init so checkout reuses the repo ([5cbfc63](https://github.com/AtomiCloud/actions.setup-nix/commit/5cbfc6348513b269b40ce5d1a95dc4591550a514))
* whole-store darwin push, eval-cache persist, reftable checkout ([9464eff](https://github.com/AtomiCloud/actions.setup-nix/commit/9464effeecab8fea301cea2fa2250e3f64bb2659))


### ✨ Features ✨

* enable lazy-trees on Determinate Nix paths ([37e14c2](https://github.com/AtomiCloud/actions.setup-nix/commit/37e14c279b5111506371d4d7c6266e68b6ceb012))
* lazy-trees, whole-store darwin push, eval cache, reftable ([#17](https://github.com/AtomiCloud/actions.setup-nix/issues/17)) ([6ab3aee](https://github.com/AtomiCloud/actions.setup-nix/commit/6ab3aee5131121c5c9303e68c7be9513702c1b2a))

## [3.1.2](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.1.1...v3.1.2) (2026-06-12)


### 🐛 Bug Fixes 🐛

* re-own cache tree at push time, not only at setup ([61e3a58](https://github.com/AtomiCloud/actions.setup-nix/commit/61e3a584f15d80f7991b1e3d1ce98de4996463ea))
* re-own cache tree at push time, not only at setup ([#16](https://github.com/AtomiCloud/actions.setup-nix/issues/16)) ([acde4f0](https://github.com/AtomiCloud/actions.setup-nix/commit/acde4f08abd7179af3aec93f408fd74ab39c8b86))

## [3.1.1](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.1.0...v3.1.1) (2026-06-11)


### 🐛 Bug Fixes 🐛

* own darwin cache path so the post-push hook can write ([1676771](https://github.com/AtomiCloud/actions.setup-nix/commit/1676771e0511ab695a06fbccdb72ee52512dc201))
* own darwin cache path so the post-push hook can write ([#15](https://github.com/AtomiCloud/actions.setup-nix/issues/15)) ([1b9e41f](https://github.com/AtomiCloud/actions.setup-nix/commit/1b9e41fb26be595e77aaa41bac98d1732b3be5d5))

## [3.1.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v3.0.0...v3.1.0) (2026-06-11)


### ✨ Features ✨

* implement macOS Namespace file:// binary cache + auto push hook ([01336a1](https://github.com/AtomiCloud/actions.setup-nix/commit/01336a16edd11bcee22511d1ceae8fe79b67e0c1))
* support namespacelabs cache on macOS via file:// binary cache ([d0109c8](https://github.com/AtomiCloud/actions.setup-nix/commit/d0109c8049de4dd4e887c344885390a749fca593))
* support namespacelabs cache on macOS via file:// binary cache ([#14](https://github.com/AtomiCloud/actions.setup-nix/issues/14)) ([5f5ff37](https://github.com/AtomiCloud/actions.setup-nix/commit/5f5ff375aeba9eb64c243f355c9aa47cd4bbbd39))

## [Unreleased]

### ✨ Features ✨

- **macOS Namespace cache**: `namespacelabs: 'true'` now works on macOS runners. Because the
  APFS root volume is sealed (no `/nix` mount), the action persists a local `file://` binary
  cache on a Namespace cache volume and pushes realized devShell closures back at end of job
  via an automatic post hook. This **supersedes** the previous "use non-namespacelabs version
  for macos" guidance — macOS callers can now use `namespacelabs: 'true'` with the standard
  cache labels. See the README for runner labels and operational semantics.

## [3.0.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v2.6.0...v3.0.0) (2026-06-10)


### ✨ Features ✨

* **breaking:** release new major for upgraded sub-actions ([8390abf](https://github.com/AtomiCloud/actions.setup-nix/commit/8390abfc4e954213d5c5432defe39c50f555baae))
* **breaking:** upgrade sub-actions to latest major versions ([#13](https://github.com/AtomiCloud/actions.setup-nix/issues/13)) ([0d56956](https://github.com/AtomiCloud/actions.setup-nix/commit/0d569565226b4885b1c68d7ff2d1d72d9e5a92f6))
* upgrade sub-actions to latest versions ([79a522c](https://github.com/AtomiCloud/actions.setup-nix/commit/79a522c29928379b63d86e110e172576daae5402))

## [2.6.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v2.5.1...v2.6.0) (2025-07-16)


### 🐛 Bug Fixes 🐛

* remove attic-related CI ([ebc4b32](https://github.com/AtomiCloud/actions.setup-nix/commit/ebc4b32ae39920834c46d131bddeba50a3f78578))


### ✨ Features ✨

* change default of attic to false ([4407a27](https://github.com/AtomiCloud/actions.setup-nix/commit/4407a27683494e561f58c7d93dca1de8d582e371))
* change default of attic to false ([#12](https://github.com/AtomiCloud/actions.setup-nix/issues/12)) ([e2ff764](https://github.com/AtomiCloud/actions.setup-nix/commit/e2ff764ddecc2ffb2591513179c65b28053791c4))

## [2.5.1](https://github.com/AtomiCloud/actions.setup-nix/compare/v2.5.0...v2.5.1) (2025-06-25)


### 🐛 Bug Fixes 🐛

* correct use attic substituters ([e463bb9](https://github.com/AtomiCloud/actions.setup-nix/commit/e463bb965bcbfb94205ea0b661719c1da265ef12))

## [2.5.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v2.4.0...v2.5.0) (2025-06-17)


### 🐛 Bug Fixes 🐛

* incorrect workflow wait ([7672a6c](https://github.com/AtomiCloud/actions.setup-nix/commit/7672a6ca29b917ef294f2434ed746f829b5b0d62))
* use non-namespacelabs version for macos ([d385c6f](https://github.com/AtomiCloud/actions.setup-nix/commit/d385c6ffa32da3a74789846d41c29fc04e47eab0))


### ✨ Features ✨

* allow using attic token ([fcc736d](https://github.com/AtomiCloud/actions.setup-nix/commit/fcc736d415125566270b3a931c4c45d9e91c3376))
* cache nix shells ([234adf0](https://github.com/AtomiCloud/actions.setup-nix/commit/234adf03dd94efc61b403a3a97fb11767459c249))
* only push shells on tag release ([8374be1](https://github.com/AtomiCloud/actions.setup-nix/commit/8374be17d8511dabaf8d9bc08b716412786beba3))
* use substituters directly ([302cad0](https://github.com/AtomiCloud/actions.setup-nix/commit/302cad08064faffecfb90783e6fe5db99ea279b3))

## [2.4.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v2.3.0...v2.4.0) (2025-04-13)


### ✨ Features ✨

* **default:** migrate to atomiutils from coreutils ([#8](https://github.com/AtomiCloud/actions.setup-nix/issues/8)) ([0db2657](https://github.com/AtomiCloud/actions.setup-nix/commit/0db26573bc3e3c49c7f51404092402a290c46f38))
* **default:** migrate to atomiutils from coreutils ([dbafc15](https://github.com/AtomiCloud/actions.setup-nix/commit/dbafc159799110d1b9a41499f4cecbd07c1656e9))

## [2.3.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v2.2.0...v2.3.0) (2025-04-13)


### ✨ Features ✨

* **default:** upgrade to use authbot to allow ruleset ([#7](https://github.com/AtomiCloud/actions.setup-nix/issues/7)) ([19187dc](https://github.com/AtomiCloud/actions.setup-nix/commit/19187dc843fa38f9c97b4149b4105101c11c304c))
* **default:** upgrade to use authbot to allow ruleset ([a9c067b](https://github.com/AtomiCloud/actions.setup-nix/commit/a9c067b81a06d7d0fa52bbe943cbe53e99a44643))

## [2.2.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v2.1.0...v2.2.0) (2025-04-13)


### 🐛 Bug Fixes 🐛

* **action:** allow weak pin on gha ([667e11a](https://github.com/AtomiCloud/actions.setup-nix/commit/667e11a9dbbf861346753246b523eccd3157a6cc))
* **action:** checkout git repository ([#6](https://github.com/AtomiCloud/actions.setup-nix/issues/6)) ([e115d07](https://github.com/AtomiCloud/actions.setup-nix/commit/e115d079e2bff6e3330f68397da40b871f2c5123))
* **action:** checkout git repository ([e1c5219](https://github.com/AtomiCloud/actions.setup-nix/commit/e1c5219a655aefd94ccebac23bf91589c10666f0))
* **action:** temporarily depend on v1 ([5380e20](https://github.com/AtomiCloud/actions.setup-nix/commit/5380e201d5b4ea745f77d1f896386fa9683048e6))
* **action:** upgrade to v2 setup-nix ([885c6e7](https://github.com/AtomiCloud/actions.setup-nix/commit/885c6e78e182f4a11e9d6e298fa08c1f0b571916))


### ✨ Features ✨

* **ci:** switch to using rulesets for CI ([#5](https://github.com/AtomiCloud/actions.setup-nix/issues/5)) ([988a0a2](https://github.com/AtomiCloud/actions.setup-nix/commit/988a0a2291e19b8c921b5cd1922480945540b6ae))
* **ci:** switch to using rulesets for CI ([d80bfe1](https://github.com/AtomiCloud/actions.setup-nix/commit/d80bfe1e2628ce968c882ec4a1a1cc9c7bc122d6))

## [2.1.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v2.0.0...v2.1.0) (2025-04-12)


### ✨ Features ✨

* **default:** allow not using auth-bot ([#4](https://github.com/AtomiCloud/actions.setup-nix/issues/4)) ([398d69c](https://github.com/AtomiCloud/actions.setup-nix/commit/398d69c95fae7cd8b2cfb23afe89a9d1538ce096))
* **default:** allow not using auth-bot ([b992c45](https://github.com/AtomiCloud/actions.setup-nix/commit/b992c455aa51a9bdede24ed47bcb1cc6c49aa448))

## [2.0.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v1.3.2...v2.0.0) (2025-03-23)


### 🐛 Bug Fixes 🐛

* added input check for native ([9abbf76](https://github.com/AtomiCloud/actions.setup-nix/commit/9abbf769c5b22e00042c01ca07c278cc7e678a60))
* commented out namespace lab checkout ([8d94232](https://github.com/AtomiCloud/actions.setup-nix/commit/8d942329450bd5fc10cdc7e578f9da74491e4ed4))
* removed namespace labs if checks from action ([6da1f3c](https://github.com/AtomiCloud/actions.setup-nix/commit/6da1f3cce31fca46800cf073d4c8421c8018e948))
* removed namespace labs inputs ([5904466](https://github.com/AtomiCloud/actions.setup-nix/commit/5904466b1f170d038535c2734e5ad3c6dac47d6c))
* renamed local_action ([fd15ced](https://github.com/AtomiCloud/actions.setup-nix/commit/fd15cedce2a0cd87bb7d5ce5e1ed71834816eb93))


### ✨ Features ✨

* added token gen to action to allow auth-bot commits on main ([#3](https://github.com/AtomiCloud/actions.setup-nix/issues/3)) ([27fd36a](https://github.com/AtomiCloud/actions.setup-nix/commit/27fd36af082d42ad46347a067ba1ad4e04e82485))
* added token gen to allow auth-bot code commits on protected branch ([98e8bc3](https://github.com/AtomiCloud/actions.setup-nix/commit/98e8bc3cdd4fd7d522a34a9de0f8576cc90d44db))


### 🗑️ Removed 🗑

* removed namespacelab checkout action ([f236960](https://github.com/AtomiCloud/actions.setup-nix/commit/f236960ff3cd4d8b21abc7fbd1677883a587b619))

## [1.3.2](https://github.com/AtomiCloud/actions.setup-nix/compare/v1.3.1...v1.3.2) (2025-03-04)


### 🐛 Bug Fixes 🐛

* **default:** remove deprecated magic nix cache ([cd7058e](https://github.com/AtomiCloud/actions.setup-nix/commit/cd7058e2971277e90918e43c80383fbbac72c64c))


### 📝 Documentation Updates 📝

* better description for short-length ([102b423](https://github.com/AtomiCloud/actions.setup-nix/commit/102b42370190aa1038486ca795c09a017b87e488))

## [1.3.1](https://github.com/AtomiCloud/actions.setup-nix/compare/v1.3.0...v1.3.1) (2025-01-28)


### 🐛 Bug Fixes 🐛

* incorrect short-length propogation ([2aeff6c](https://github.com/AtomiCloud/actions.setup-nix/commit/2aeff6c1b6bfcd5503b3c91e758dcb9428235a43))

## [1.3.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v1.2.1...v1.3.0) (2025-01-27)


### 🐛 Bug Fixes 🐛

* allow major and minor tags to be published ([af8b03e](https://github.com/AtomiCloud/actions.setup-nix/commit/af8b03e9949f45b40251b53c5c58a7ab13e43484))


### ✨ Features ✨

* pinned to major, added slug action ([34f2869](https://github.com/AtomiCloud/actions.setup-nix/commit/34f2869557c42058dc67db0bce3bd92ff0ef9dd3))
* update actions to latest release ([0459029](https://github.com/AtomiCloud/actions.setup-nix/commit/04590295d778d368c8976e34ee25645a46aadfb6))
* upgrade infrastructure ([75081e9](https://github.com/AtomiCloud/actions.setup-nix/commit/75081e9ac73fa887007e0b1a48986dcb0e633b22))

## [1.2.1](https://github.com/AtomiCloud/actions.setup-nix/compare/v1.2.0...v1.2.1) (2024-02-24)


### 🐛 Bug Fixes 🐛

* force bump ([c34aa3d](https://github.com/AtomiCloud/actions.setup-nix/commit/c34aa3da3e39bf08b909577b68a06ac294f8e5d5))

## [1.2.0](https://github.com/AtomiCloud/actions.setup-nix/compare/v1.1.0...v1.2.0) (2024-02-24)


### 🐛 Bug Fixes 🐛

* incorrect actions ([13bc595](https://github.com/AtomiCloud/actions.setup-nix/commit/13bc5957056a78d3529c3558e5add5a9c9d654da))
* incorrect actions ([82fa615](https://github.com/AtomiCloud/actions.setup-nix/commit/82fa6158e112bbbfd85ae7e073f217adc14cb3da))
* incorrect actions ([8c2bca8](https://github.com/AtomiCloud/actions.setup-nix/commit/8c2bca8a8dbbad7255cdf1e119a8c4da1b64728e))


### ✨ Features ✨

* use different cache key for releaser ([1f33900](https://github.com/AtomiCloud/actions.setup-nix/commit/1f33900f4e7d7e836d6cbef206653df476d23725))

## [1.1.0](https://github.com/AtomiCloud/action.setup-nix/compare/v1.0.0...v1.1.0) (2024-02-24)


### ✨ Features ✨

* initial commit ([7313ab1](https://github.com/AtomiCloud/action.setup-nix/commit/7313ab18bc62ebd1e86080afbcfbc0e5238f9c03))


### 📝 Documentation Updates 📝

* improve docs for readme ([956b622](https://github.com/AtomiCloud/action.setup-nix/commit/956b622d96e77e77e1d05e1568bd9395ae7efb2a))

## 1.0.0 (2024-02-24)


### ✨ Features ✨

* initial commit ([68d440a](https://github.com/AtomiCloud/action.setup-nix/commit/68d440a15f147cd4fbe13be5a60cdd0ec3b1c93d))

## [1.2.0](https://github.com/AtomiCloud/atomici-ns-action/compare/v1.1.0...v1.2.0) (2024-02-24)


### 🐛 Bug Fixes 🐛

* incorrect if expressions ([670f836](https://github.com/AtomiCloud/atomici-ns-action/commit/670f836669bda1df9e7383b9a559c854a6723bf6))


### ✨ Features ✨

* upgrade to use self for CI ([5f5c966](https://github.com/AtomiCloud/atomici-ns-action/commit/5f5c9669a7bbf3a9eb6bb489d5c30afb60d24627))

## [1.1.0](https://github.com/AtomiCloud/atomici-ns-action/compare/v1.0.0...v1.1.0) (2024-02-24)


### 🐛 Bug Fixes 🐛

* incorrect condition expression ([dbc5d7b](https://github.com/AtomiCloud/atomici-ns-action/commit/dbc5d7b88a7b1363f519604e435d979b3a6decd0))


### ✨ Features ✨

* update branding and self-use ([303e18e](https://github.com/AtomiCloud/atomici-ns-action/commit/303e18ee75b43bd0867a9cd392dbc6d25b475caf))

## 1.0.0 (2024-02-24)


### 🐛 Bug Fixes 🐛

* formatting in release ([8f31290](https://github.com/AtomiCloud/atomici-ns-action/commit/8f31290e2579ec21f630f49bf676c59c74626f8b))


### ✨ Features ✨

* include checkout and native compatible ([383ae00](https://github.com/AtomiCloud/atomici-ns-action/commit/383ae00d1b7367b27ddfbfae4680f20e3d12d773))
* initial commit ([a50bc8c](https://github.com/AtomiCloud/atomici-ns-action/commit/a50bc8c06c80abbafe19c5141bc6545c6200c166))
