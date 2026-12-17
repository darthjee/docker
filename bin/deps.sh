#!/bin/bash

DEPS_MAX_DEPTH=30

# Prints the external/internal image references (one per line) used by a
# Dockerfile, skipping references to previous build stages (aliases).
function dockerfile_bases() {
  local dockerfile=$1

  awk '
    tolower($1) == "from" {
      ref = ""
      for (i = 2; i <= NF; i++) {
        if ($i ~ /^--/) continue
        ref = $i
        break
      }
      if (ref == "") next
      if (!(ref in aliases)) print ref
      for (j = i + 1; j < NF; j++) {
        if (tolower($j) == "as") aliases[$(j + 1)] = 1
      }
    }
  ' "$dockerfile" | awk '!seen[$0]++'
}

# Prints a note when a repo-controlled image reference is older than the
# current version of that image (empty output otherwise).
function new_version_note() {
  local name=$1
  local version=$2
  local latest

  [ -f "$name/$version/Dockerfile" ] || return 0
  latest=$(current_version "$name")
  [ -z "$latest" ] || [ "$latest" = "$version" ] && return 0

  local text="(new version: darthjee/$name:$latest)"
  if [ -t 1 ] && [ -z "$NO_COLOR" ]; then
    printf ' \033[33m%s\033[0m' "$text"
  else
    printf ' %s' "$text"
  fi
}

function deps_tree() {
  local ref=$1
  local depth=$2
  local annotate=${3:-false}
  local indent=''
  local i

  for ((i = 0; i < depth; i++)); do indent="$indent  "; done

  local name=${ref%%:*}
  local version=${ref#*:}
  name=${name#darthjee/}

  local note=''
  if [ "$annotate" = true ] && [ "$depth" -gt 0 ] && [ "$ref" != "$name" ]; then
    note=$(new_version_note "$name" "$version")
  fi
  echo "${indent}${ref}${note}"

  if [ "$ref" = "$name" ] || [ ! -f "$name/$version/Dockerfile" ]; then
    return 0
  fi

  if [ "$depth" -ge "$DEPS_MAX_DEPTH" ]; then
    return 0
  fi

  local base
  while read -r base; do
    [ -n "$base" ] && deps_tree "$base" $((depth + 1)) "$annotate"
  done < <(dockerfile_bases "$name/$version/Dockerfile")
}

function deps() {
  local arg=$2

  if [ -z "$arg" ]; then
    echo "Usage: $0 deps <image[:version]>" >&2
    return 1
  fi

  arg=${arg#darthjee/}
  local image=${arg%%:*}
  local version=''
  [[ "$arg" == *:* ]] && version=${arg#*:}

  if [ ! -d "$image" ] || [ -z "$(current_version "$image")" ]; then
    echo "Unknown image: $image" >&2
    return 1
  fi

  [ -z "$version" ] && version=$(current_version "$image")

  if [ ! -f "$image/$version/Dockerfile" ]; then
    echo "Version $version not found for image $image" >&2
    return 1
  fi

  local annotate=false
  [ "$version" = "$(current_version "$image")" ] && annotate=true

  deps_tree "darthjee/$image:$version" 0 "$annotate"
}
