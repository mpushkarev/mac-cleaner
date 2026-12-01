#!/usr/bin/env bash

declare -a CLEANUP_PATHS=()

# ==== Internal ====

_paths_load() {
  local file="$1"
  local path

  [[ -f "$file" ]] || {
    printf 'Paths file not found: %s\n' "$file" >&2
    return 1
  }

  while IFS= read -r path || [[ -n "$path" ]]; do
    # Skip empty lines and comments
    [[ -z "$path" || "$path" == \#* ]] && continue

    # Expand $HOME
    case "$path" in
      '$HOME') path="$HOME" ;;
      '$HOME/'*) path="${HOME}${path#'$HOME'}" ;;
    esac

    CLEANUP_PATHS+=("$path")
  done < "$file"
}

# ==== Public ====

paths_soft() {
  CLEANUP_PATHS=()
  _paths_load "$APP_DIR/data/soft.paths"
}

paths_purge() {
  CLEANUP_PATHS=()
  _paths_load "$APP_DIR/data/soft.paths" || return 1
  _paths_load "$APP_DIR/data/purge.paths"
}
