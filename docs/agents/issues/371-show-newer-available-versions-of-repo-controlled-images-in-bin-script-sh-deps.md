## Description

`bin/script.sh deps <image[:version]>` prints the dependency tree of an image, but never tells whether a dependency has a newer version available in this repo. For example, `darthjee/taa:2.0.0` depends on `darthjee/scripts:0.15.0`, while `darthjee/scripts:0.16.0` already exists.

The command should annotate outdated dependencies, with colors to make it clear.

## Rules

- Only images controlled by this repo (`darthjee/*` with a directory in the repo) are checked. External images (e.g. `alpine`, `ruby`) are never flagged.
- Annotation is shown only when a newer version exists than the one listed.
- "Latest" is the value in the `version` file (`current_version <image>`).
- If the root image is itself not the latest version (e.g. `deps taa:1.7.0` while taa is `2.0.0`), no annotations are shown at all: neither on the root nor on any dependency. The plain tree is printed.
- The root image is never annotated, even when it is the latest.
- Dependencies are expanded as today, from the listed (old) version's Dockerfile, not the new one; the same annotation applies at every level of the tree.

## Expected output

```
darthjee/taa:2.0.0
  darthjee/scripts:0.15.0 (new version: darthjee/scripts:0.16.0)
    alpine:3.24.4
  darthjee/rails_yarn:2.0.0
    darthjee/scripts:0.15.0 (new version: darthjee/scripts:0.16.0)
      alpine:3.24.4
    darthjee/ruby_node:2.0.0
      darthjee/ruby_3412:1.0.0 (new version: darthjee/ruby_3412:1.0.1)
        darthjee/scripts:0.15.0 (new version: darthjee/scripts:0.16.0)
          alpine:3.24.4
        ruby:3.4.12
```

The `(new version: ...)` suffix is colored (e.g. yellow/green) so it stands out.

## Notes

- Implementation lives in `bin/deps.sh` (`deps_tree`), which already has `current_version <image>` available to find the latest version.
- Colors are disabled when stdout is not a TTY or `NO_COLOR` is set.
- Fix vs. new version: a change to `bin/` tooling only; no image version bump needed.
