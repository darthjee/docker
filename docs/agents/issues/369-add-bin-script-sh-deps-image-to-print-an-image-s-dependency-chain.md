# Issue: Add bin/script.sh deps <image> to print an image's dependency chain

## Description

Add a new command, callable through `bin/script.sh` (e.g. `bin/script.sh deps <image>`), that receives an image name and prints the images it depends on (transitively), including versions. The chain stops at images that are not controlled by this repository (e.g. `alpine`, `ruby`).

### Example

`darthjee/taa` depends on `darthjee/rails_yarn` and `darthjee/scripts`; `darthjee/rails_yarn` depends on `darthjee/ruby_node`; `darthjee/ruby_node` depends on `darthjee/ruby_3412`; `darthjee/ruby_3412` depends on `ruby` and `darthjee/scripts`; `darthjee/scripts` depends on `alpine`. `ruby` and `alpine` are external, so the chain stops there.

## Input

- The image can be passed as `darthjee/<image>` or just `<image>` (e.g. `taa` or `darthjee/taa`).
- A version is optional: `taa:2.0.0`, `darthjee/taa:2.0.0`, `taa`, `darthjee/taa`.
- When no version is given, the latest version is used (recorded in the `version` file / newest version folder).
- `circleci_*` and `production_*` images are supported with the same logic (their chains end at external images such as `cimg/*`).

## Expected Behavior

- The report is an **indented tree**: each dependency is shown with its version under its parent; shared dependencies (e.g. `scripts`) are repeated under each parent that uses them.
- The chain follows images controlled by this repository and stops at external images (e.g. `alpine:3.24.4`, `ruby:3.4.12`).
- An unknown image, or a version folder that does not exist, prints a clear error message and exits with status 1 (no silent fallback to latest).

## Solution

- Dependencies are derived from the `FROM` lines of `<image>/<version>/Dockerfile`, including multi-stage references (`FROM ... AS scripts`); `FROM base`/`builder` stage aliases must be resolved/ignored, not treated as images.
- An image is "controlled by this repository" when a matching `<image>/<version>` folder exists; otherwise it is external and ends the chain.
- Follow the existing pattern in `bin/`: a new file (e.g. `bin/deps.sh`) sourced by `bin/script.sh`, with a new case entry and a line in `help()`.
- Update `AGENTS.md` / docs for `bin/script.sh` with the new command.
- Owner: `architect` (build tooling in `bin/` and root-level docs).
