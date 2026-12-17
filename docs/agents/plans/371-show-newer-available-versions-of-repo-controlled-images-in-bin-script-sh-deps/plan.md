# Plan: Show newer available versions of repo-controlled images in bin/script.sh deps

Issue: [371-show-newer-available-versions-of-repo-controlled-images-in-bin-script-sh-deps.md](../../issues/371-show-newer-available-versions-of-repo-controlled-images-in-bin-script-sh-deps.md)

## Overview
Extend `deps_tree` in `bin/deps.sh` so that every repo-controlled dependency whose version is older than `current_version` (from the `version` file) is suffixed with a colored `(new version: darthjee/<image>:<latest>)` note. The root is never annotated, and if the root itself is outdated no annotations are printed at all.

## Context
`deps <image[:version]>` prints the tree from `FROM` lines. `deps_tree` already splits `ref` into `name`/`version` and detects repo-controlled images by the existence of `<name>/<version>/Dockerfile`. `current_version <image>` (bin/archive.sh / bin/init.sh) reads the `version` file.

## Implementation Steps

### Step 1 — Annotate outdated dependencies
In `bin/deps.sh`, add a helper that, for a repo-controlled `darthjee/<name>:<version>` ref, compares `<version>` with `current_version <name>` and returns the suffix ` (new version: darthjee/<name>:<latest>)` when they differ. `deps_tree` takes an extra `annotate` flag, prints the suffix (colored with ANSI yellow/green) only for depth > 0 and when `annotate` is true, and passes the flag down unchanged. External images (no repo directory) are never annotated. Children are still expanded from the listed (old) version's Dockerfile.

### Step 2 — Root and color handling
In `deps()`, set `annotate` to false when the requested version differs from `current_version`, so `deps taa:1.7.0` prints the plain tree. Enable colors only when stdout is a TTY and `NO_COLOR` is unset (`[ -t 1 ] && [ -z "$NO_COLOR" ]`); otherwise emit the suffix without escape codes.

### Step 3 — Docs
Update the `deps` row in `AGENTS.md` and the `deps.sh` row in `docs/agents/architecture.md` to mention the new-version notes.

## Files to Change
- `bin/deps.sh` — annotate outdated repo-controlled dependencies, color handling, root rule
- `AGENTS.md` — describe the new output
- `docs/agents/architecture.md` — update the `deps.sh` description

## CI Checks
- Manual: `bin/script.sh deps taa` (shows annotations; `scripts:0.15.0` → `0.16.0`), `bin/script.sh deps taa:1.7.0` (no annotations), `bin/script.sh deps taa | cat` (no color codes).

## Notes
- No image version bump is needed: only `bin/` tooling changes.
- Owner: architect (root-level `bin/` tooling; no specialist agent covers it).
