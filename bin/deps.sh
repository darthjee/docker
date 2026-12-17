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

function deps_tree() {
  local ref=$1
  local depth=$2
  local indent=''
  local i

  for ((i = 0; i < depth; i++)); do indent="$indent  "; done
  echo "${indent}${ref}"

  local name=${ref%%:*}
  local version=${ref#*:}
  name=${name#darthjee/}

  if [ "$ref" = "$name" ] || [ ! -f "$name/$version/Dockerfile" ]; then
    return 0
  fi

  if [ "$depth" -ge "$DEPS_MAX_DEPTH" ]; then
    return 0
  fi

  local base
  while read -r base; do
    [ -n "$base" ] && deps_tree "$base" $((depth + 1))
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

  deps_tree "darthjee/$image:$version" 0
}
