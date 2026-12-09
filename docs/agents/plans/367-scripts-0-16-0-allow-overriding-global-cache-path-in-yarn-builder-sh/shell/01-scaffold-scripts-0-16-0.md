# Scaffold scripts 0.16.0

Run `bin/script.sh init scripts 0.16.0`. The explicit version is required: without it, `bin/init.sh` bumps the **last** component (`0.15.0` → `0.15.1`), but the issue asks for `0.16.0`. The command copies `scripts/0.15.0` to `scripts/0.16.0` and updates `scripts=` in the `version` file. `scripts` has no `circleci_`/`production_` counterparts, so those are skipped.

Verify that `version` now reads `scripts=0.16.0` and that `scripts/0.16.0/` is a full copy of `0.15.0`.

## Files to Change
- `scripts/0.16.0/` — new version directory (copy of `0.15.0`)
- `version` — `scripts=0.16.0` (written by `bin/script.sh init`)
