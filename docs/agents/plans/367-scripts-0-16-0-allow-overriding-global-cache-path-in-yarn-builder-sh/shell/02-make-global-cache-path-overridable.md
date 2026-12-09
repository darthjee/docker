# Make GLOBAL_CACHE_PATH overridable

In `scripts/0.16.0/home/builder/yarn_builder.sh`, replace the hard-coded

```bash
GLOBAL_CACHE_PATH=/usr/local/share/.cache/yarn/v6
```

with a fallback in the same style as `APP_DIR`:

```bash
if [ ! "$GLOBAL_CACHE_PATH" ]; then
  GLOBAL_CACHE_PATH=$(yarn cache dir)
fi
```

1. If `GLOBAL_CACHE_PATH` is set in the environment, it is used as-is.
2. Otherwise it is resolved from `yarn cache dir`.

Leave `USER_CACHE_PATH`, `NEW_PACKAGES_PATH` and the rest of the script unchanged. `yarn` being absent is not a concern (the script already needs it for `yarn install`). Do not touch `scripts/0.15.0`.

## Files to Change
- `scripts/0.16.0/home/builder/yarn_builder.sh` — `GLOBAL_CACHE_PATH` from env, falling back to `yarn cache dir`
