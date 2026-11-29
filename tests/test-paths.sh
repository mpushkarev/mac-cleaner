#!/usr/bin/env bash

set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"

source "$APP_DIR/lib/paths.sh"

echo "==== SOFT ===="

paths_soft

printf 'Paths: %s\n' "${#CLEANUP_PATHS[@]}"

for path in "${CLEANUP_PATHS[@]}"; do
  printf '%s\n' "$path"
done

echo
echo "==== PURGE ===="

paths_purge

printf 'Paths: %s\n' "${#CLEANUP_PATHS[@]}"

for path in "${CLEANUP_PATHS[@]}"; do
  printf '%s\n' "$path"
done
