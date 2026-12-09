# Issue: scripts 0.16.0: allow overriding GLOBAL_CACHE_PATH in yarn_builder.sh

## Description
`scripts/0.15.0/home/builder/yarn_builder.sh` snapshots the yarn cache, runs `yarn install`, and copies the newly added packages to `$HOME_DIR/yarn/new`, so multi-stage builds can ship only the new packages.

## Problem
`GLOBAL_CACHE_PATH` is hard-coded to `/usr/local/share/.cache/yarn/v6`, so it cannot be overridden from the environment (unlike `APP_DIR`, which falls back to a default only when unset), and nothing else (such as `HOME_DIR`) moves it. Builds whose yarn cache lives elsewhere cannot use the script.

## Expected Behavior
In `scripts:0.16.0`, `yarn_builder.sh` uses `GLOBAL_CACHE_PATH` from the environment when it is set, and otherwise falls back to the path reported by `yarn cache dir`.

## Solution

Create `scripts:0.16.0` (copied from `0.15.0`) and change `yarn_builder.sh` so that `GLOBAL_CACHE_PATH` is resolved as follows:

1. If `GLOBAL_CACHE_PATH` is set in the environment, use it as-is.
2. Otherwise, ask yarn for it: `GLOBAL_CACHE_PATH=$(yarn cache dir)`.

### Scope

- In scope: making `GLOBAL_CACHE_PATH` overridable from the environment in `yarn_builder.sh` (new `scripts:0.16.0`), defaulting to `yarn cache dir`.
- Out of scope (paths): `USER_CACHE_PATH` (`$HOME_DIR/yarn/cached`) and `NEW_PACKAGES_PATH` (`$HOME_DIR/yarn/new`) stay as they are; they already move with `HOME_DIR`.
- Out of scope (images): images using `scripts:0.15.0` (e.g. `rails_yarn`, `production_rails_yarn`, `taap`) are not bumped here; that will be done later, separately.
- Out of scope (tests): no automated test is added for `yarn_builder.sh`.

### Documentation

- `scripts/0.16.0/README.md` documents the `GLOBAL_CACHE_PATH` variable for `yarn_builder.sh` and its fallback to `yarn cache dir`.

### Alternatives considered

- Same `if [ ! "$GLOBAL_CACHE_PATH" ]` fallback as `APP_DIR`, with the hard-coded `/usr/local/share/.cache/yarn/v6` default; simplest, but keeps a path that may not match the actual yarn setup.
- `${GLOBAL_CACHE_PATH:-...}` one-liner; same behavior as above, different style from the rest of the script.
- A command-line flag; rejected, since all script arguments are forwarded to `yarn install`.

`yarn cache dir` was chosen so the default always matches the real cache location of the yarn install running the build. Its result depends on the user running the script (root → `/usr/local/share/.cache/yarn/v6`, a regular user → `~/.cache/yarn/v6`).

### Edge cases

- `yarn` not being installed is not a concern: the script already requires it to run `yarn install`.
