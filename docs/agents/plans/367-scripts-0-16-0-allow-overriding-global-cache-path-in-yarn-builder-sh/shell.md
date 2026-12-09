# Plan: scripts 0.16.0: allow overriding GLOBAL_CACHE_PATH in yarn_builder.sh

Issue: [367-scripts-0-16-0-allow-overriding-global-cache-path-in-yarn-builder-sh.md](../../issues/367-scripts-0-16-0-allow-overriding-global-cache-path-in-yarn-builder-sh.md)

## Overview
Scaffold `scripts:0.16.0` from `0.15.0`, make `GLOBAL_CACHE_PATH` in `builder/yarn_builder.sh` overridable (fallback: `yarn cache dir`), and document it in the new README.

## Context
In `scripts/0.15.0/home/builder/yarn_builder.sh`, `GLOBAL_CACHE_PATH` is hard-coded to `/usr/local/share/.cache/yarn/v6`; nothing (not even `HOME_DIR`) can move it. Per [contributing.md](../../contributing.md#versioning), a published version is not altered, so this goes into a new version, `0.16.0`.

## Steps

- [01 — Scaffold scripts 0.16.0](shell/01-scaffold-scripts-0-16-0.md)
- [02 — Make GLOBAL_CACHE_PATH overridable](shell/02-make-global-cache-path-overridable.md)
- [03 — Document GLOBAL_CACHE_PATH in the README](shell/03-document-global-cache-path.md)

## CI Checks
- `scripts`: `bin/script.sh pre_build scripts`, `bin/script.sh build scripts`, `bin/script.sh test scripts` (CI job: `release-scripts`)

## Notes
- Out of scope (per the issue): `USER_CACHE_PATH` and `NEW_PACKAGES_PATH` stay unchanged; images consuming `scripts:0.15.0` (`rails_yarn`, `production_rails_yarn`, `taap`, …) are **not** bumped here; no automated test is added for `yarn_builder.sh`.
- `yarn cache dir` depends on the user running the script (root → `/usr/local/share/.cache/yarn/v6`, regular user → `~/.cache/yarn/v6`). Current consumers run it as root, so their behavior is unchanged.
- The `version` file is a root-level file; it is updated by `bin/script.sh init` itself (step 01), not edited by hand.
