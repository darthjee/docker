# Document GLOBAL_CACHE_PATH in the README

In `scripts/0.16.0/README.md`, extend the `yarn_builder.sh` entry under **Scripts structure → builder/** to say that the yarn cache location can be set through the `GLOBAL_CACHE_PATH` environment variable, and that when it is unset the script uses the path reported by `yarn cache dir` (which depends on the user running the build, e.g. `/usr/local/share/.cache/yarn/v6` for root). Follow [image-readme.md](../../../image-readme.md) conventions.

## Files to Change
- `scripts/0.16.0/README.md` — document `GLOBAL_CACHE_PATH` for `yarn_builder.sh`
