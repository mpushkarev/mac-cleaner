#!/usr/bin/env bash

set -Eeuo pipefail
trap cleanup SIGINT SIGTERM ERR EXIT

APP_NAME="mac-cleaner"
CLI_COMMAND="free-my-mac"

resolve_script_path() {
  local source="${BASH_SOURCE[0]}"
  local dir

  while [[ -L "$source" ]]; do
    dir="$(cd -P "$(dirname "$source")" >/dev/null 2>&1 && pwd)" || return 1
    source="$(readlink "$source")" || return 1

    [[ "$source" = /* ]] || source="$dir/$source"
  done

  dir="$(cd -P "$(dirname "$source")" >/dev/null 2>&1 && pwd)" || return 1

  printf '%s/%s\n' "$dir" "$(basename "$source")"
}

SCRIPT_PATH="$(resolve_script_path)"
BIN_DIR="$(dirname "$SCRIPT_PATH")"
APP_DIR="$(cd "$BIN_DIR/.." >/dev/null 2>&1 && pwd -P)"

source "$APP_DIR/lib/utils.sh"
source "$APP_DIR/lib/cleaner.sh"
source "$APP_DIR/lib/stats.sh"
source "$APP_DIR/lib/update.sh"

version() {
  cat "$APP_DIR/VERSION"
}

usage() {
  cat <<EOF
${BOLD}Usage:${NOFORMAT}
  $CLI_COMMAND [-s | -p]
  $CLI_COMMAND <command>

${BOLD}Commands:${NOFORMAT}
  help              Print this help message and exit
  stats             Show lifetime cleanup statistics
  update            Update $APP_NAME to the latest version
  uninstall         Remove $APP_NAME from the system

${BOLD}Options:${NOFORMAT}
  -s, --soft        Perform soft clean (safe caches only, default)
  -p, --purge       Perform purge clean (deep clean)
  -v, --version     Show version information and exit

$APP_NAME v$(version)

EOF
  exit
}

cleanup() {
  trap - SIGINT SIGTERM ERR EXIT
}

ACTION="${1:-}"

case "$ACTION" in
  "" | -s | --soft) cleaner_soft ;;
  -p | --purge) cleaner_purge ;;
  -sp | -ps) cleaner_soft && cleaner_purge ;;
  -v | --version) version ;;
  help) usage ;;
  stats | stat) stats_show ;;
  update) get_update ;;
  uninstall) bash "$APP_DIR/scripts/uninstall.sh" ;;
  *) log_err "Unknown \"$ACTION\" :(" && exit 1 ;;
esac
