# Plan: Add bin/script.sh deps <image> to print an image's dependency chain

Issue: [369-add-bin-script-sh-deps-image-to-print-an-image-s-dependency-chain.md](../../issues/369-add-bin-script-sh-deps-image-to-print-an-image-s-dependency-chain.md)

## Overview
Add `bin/script.sh deps <image[:version]>`, implemented in a new `bin/deps.sh`, that prints an indented tree of the transitive dependencies of an image, derived from the `FROM` lines of `<image>/<version>/Dockerfile`. The chain follows images controlled by this repository and stops at external images.

## Context
- `bin/script.sh` sources one helper per command (`bin/archive.sh`, etc.), dispatches in a `case`, and lists commands in `help()`.
- `bin/archive.sh` already has `current_version <image>` (reads the `version` file) and `image_versions <image>`; `bin/deps.sh` can reuse the same logic (sourced before it, or re-declared without clashing names).
- Dockerfiles use `FROM darthjee/<image>:<version> [as|AS] <alias>`, plus stage-alias references such as `FROM base` / `FROM base as builder`, and `FROM darthjee/scripts:<v> AS scripts`. External bases look like `ruby:3.4.12`, `alpine:3.24.4`, `cimg/...`.
- Every image family (dev, `circleci_*`, `production_*`) has `<image>/<version>/Dockerfile` and an entry in `version`.

## Implementation Steps

### Step 1 — Implement `bin/deps.sh` and wire it into `bin/script.sh`
Create `bin/deps.sh` with a `deps` function (invoked as `deps $*`, same convention as the other commands):
- Parse the argument: strip an optional `darthjee/` prefix, split an optional `:version`. With no version use `current_version <image>` from the `version` file.
- Unknown image (no `<image>` folder) or missing `<image>/<version>/` folder: print a clear error to stderr and exit 1; never fall back to latest.
- Print the root as `<image>:<version>`, then recurse over the `FROM` lines of `<image>/<version>/Dockerfile`. Extract the image reference (second token after `FROM`, ignoring `--platform=` flags), drop `AS <alias>`, record defined aliases and skip any `FROM <alias>` that refers to a previous stage.
- A reference `darthjee/<name>:<ver>` (or `<name>:<ver>`) is controlled by the repo when `<name>/<ver>/` exists: print it indented under its parent and recurse. Otherwise it is external: print it (e.g. `ruby:3.4.12`, `alpine:3.24.4`) and stop.
- Output is an indented tree (two spaces per level); shared dependencies such as `scripts` are repeated under each parent. De-duplicate identical references within a single Dockerfile only if they would be listed twice.
- Cycle guard is not required (the hierarchy is a DAG), but cap recursion depth defensively.

In `bin/script.sh`: add `source 'bin/deps.sh'`, a `"deps")` case calling `deps $*`, and a `help()` line: `$0 deps <image[:version]> # print the dependency chain of an image`.

### Step 2 — Document and verify
Update `AGENTS.md` (command table in the `bin/script.sh` section, and the `bin/` listing if it enumerates helpers) and `docs/agents/architecture.md` (helper list near line 57) with the new command. Verify manually with `bin/script.sh deps taa`, `deps darthjee/taa:2.0.0`, `deps production_taa`, `deps circleci_taa`, `deps scripts`, `deps nope` (exit 1) and `deps taa:9.9.9` (exit 1), checking the `taa -> rails_yarn/scripts -> ruby_node -> ruby_3412 -> ruby/scripts -> alpine` chain from the issue.

## Files to Change
- `bin/deps.sh` — new: argument parsing, Dockerfile `FROM` parsing, recursive tree printer, error handling.
- `bin/script.sh` — source `bin/deps.sh`, add `deps` case and `help()` line.
- `AGENTS.md` — document `bin/script.sh deps` in the command table.
- `docs/agents/architecture.md` — list `bin/deps.sh` among the helper scripts.

## CI Checks
- Repo root: `bin/script.sh deps <image>` manual checks (no CI job covers `bin/`); `.circleci/config.yml` only builds/releases images, so no image rebuild is needed.

## Notes
- Owner is `architect` (build tooling in `bin/`); no specialist agent has work, and no image version bump is required.
- Bash 3.2 compatibility (macOS) matters: avoid associative arrays and `mapfile`.
- The Dockerfile has no `ARG`-based `FROM` today; if one appears, treat an unresolvable reference as external.
