# Plan: scripts 0.16.0: allow overriding GLOBAL_CACHE_PATH in yarn_builder.sh

Issue: [367-scripts-0-16-0-allow-overriding-global-cache-path-in-yarn-builder-sh.md](../../issues/367-scripts-0-16-0-allow-overriding-global-cache-path-in-yarn-builder-sh.md)

## Overview
Release `scripts:0.16.0`, in which `yarn_builder.sh` takes `GLOBAL_CACHE_PATH` from the environment when set and otherwise falls back to `yarn cache dir`, and document the variable in the 0.16.0 README.

See [shell.md](shell.md) for the full plan.
