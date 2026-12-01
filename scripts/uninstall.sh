#!/usr/bin/env bash

set -Eeuo pipefail

# ==== Settings ====

APP_NAME="mac-cleaner"
CLI_COMMAND="free-my-mac"

LOCAL_BIN="$HOME/.local/bin"
SHARE_PATH="$HOME/.local/share/$APP_NAME"
LINK_PATH="$LOCAL_BIN/$CLI_COMMAND"

TEMP_DIR=""

# ==== Colors & Logs ====

BOLD=$'\033[1m'
RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
BLUE=$'\033[0;34m'
CYAN=$'\033[0;36m'
GRAY=$'\033[0;90m'
NF=$'\033[0m'

log_run()   { echo -e "${GRAY}▐${NF} $*"; }
log_ok()    { echo -e "${GREEN}▐${NF} $*"; }
log_info()  { echo -e "${BLUE}▐${NF} $*"; }
log_warn()  { echo -e "${YELLOW}▐${NF} $*"; }
log_err()   { echo -e "${RED}▐${NF} $*" >&2; }
log_fail()  { echo -e "${RED}▐${NF} $*" >&2; }

# ==== Internal ====

_cleanup() {
  trap - SIGINT SIGTERM ERR EXIT
}

trap 'printf "\r"; _cleanup' SIGINT SIGTERM ERR EXIT

_print_header() {
    local padding_size=5
    local color="$1"
    local title="$2"
    local spaces && printf -v spaces '%*s' "$padding_size" ""
    local text="${spaces}${title}${spaces}"
    local line && printf -v line '%*s' "${#text}" "" && line="${line// /─}"

    echo -e "${color}┌${line}┐${NF}"
    echo -e "${color}│${BOLD}${text}${NF}${color}│${NF}"
    echo -e "${color}└${line}┘${NF}"
}

_is_installed() { [[ -L "$LINK_PATH" && -d "$SHARE_PATH" ]]; }

_uninstall() {
  [[ -n "$SHARE_PATH" ]] && rm -rf "$SHARE_PATH"
  [[ -n "$LINK_PATH" ]] && rm -f "$LINK_PATH"
  return 0
}

# ==== Public ====

main() {
  _print_header "$RED" "$APP_NAME uninstaller"

  if ! _is_installed; then
      log_err "Utility is not installed o_O" && exit 0
  fi

  log_run "Uninstalling..."

  _uninstall

  log_ok "Uninstallation complete"
}

main "$@"
