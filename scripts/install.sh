#!/usr/bin/env bash

set -Eeuo pipefail

# ==== Settings ====

APP_NAME="mac-cleaner"
CLI_COMMAND="free-my-mac"

REPO_URL="https://github.com/mpushkarev/mac-cleaner.git"
REPO_BRANCH="${REPO_BRANCH:-main}"

LOCAL_BIN="$HOME/.local/bin"
SHARE_PATH="$HOME/.local/share/$APP_NAME"
LINK_PATH="$LOCAL_BIN/$CLI_COMMAND"
SHELL_CONFIG="$HOME/.zshrc"

LEGACY_DIR="$HOME/mpushkarev-projects"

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

  local verbose=false
  [[ "${1:-}" == "--verbose" ]] && verbose=true

  if [[ -n "$TEMP_DIR" && -d "$TEMP_DIR" ]]; then
    rm -rf "$TEMP_DIR"
    $verbose && log_info "Temporary files removed"
  fi
}

trap 'printf "\r"; _cleanup --verbose' SIGINT SIGTERM ERR EXIT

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

_is_s21_mac() { [[ "$(uname -s)" == "Darwin" ]] && profiles status -type enrollment 2>/dev/null | grep -Fq ".21-school.ru"; }

_get_app_repo() { TEMP_DIR="$(mktemp -d)" && git clone --depth 1 --branch "$REPO_BRANCH" "$REPO_URL" "$TEMP_DIR" &>/dev/null; }

_is_installed() { [[ -L "$LINK_PATH" && -d "$SHARE_PATH" ]]; }

_install() {
  mkdir -p "$HOME/.local/share" "$LOCAL_BIN"
  rm -rf "$SHARE_PATH"
  mv "$TEMP_DIR" "$SHARE_PATH"
  chmod +x "$SHARE_PATH/bin/free-my-mac.sh"
  ln -sfn "$SHARE_PATH/bin/free-my-mac.sh" "$LINK_PATH"
}

_ensure_path() {
  [[ ":$PATH:" == *":$LOCAL_BIN:"* ]] && return 1

  if ! grep -Fq '.local/bin' "$SHELL_CONFIG" 2>/dev/null; then
    # shellcheck disable=SC2016
    printf '\n# Added by %s\nexport PATH="$HOME/.local/bin:$PATH"\n' "$APP_NAME" >> "$SHELL_CONFIG"
    return 0
  fi

  return 0
}

_remove_legacy() {
  local removed=1

  if [[ -n "$LEGACY_DIR" && -d "$LEGACY_DIR" ]]; then
    rm -rf "$LEGACY_DIR" && removed=0
  fi

  if [[ -f "$SHELL_CONFIG" ]] && grep -q '^alias free-my-mac=' "$SHELL_CONFIG"; then
    local tmp_file
    tmp_file=$(mktemp)

    grep -v '^alias free-my-mac=' "$SHELL_CONFIG" > "$tmp_file" && cat "$tmp_file" > "$SHELL_CONFIG"
    rm -f "$tmp_file" && removed=0
  fi

  return "$removed"
}

# ==== Public ====

main() {
  _print_header "$CYAN" "$APP_NAME installer"

  if ! _is_s21_mac; then
    log_fail "This app supports School 21 Macs only!" && exit 1
  fi

  if _is_installed; then
    log_err "Already installed!"
    read -rp "▐ Reinstall anyway? [Y/n]: " answer < /dev/tty
    if [[ ! "${answer:-y}" =~ ^[Yy]$ ]]; then
      log_info "Aborted" && exit 0
    fi
  fi

  log_run "Downloading repository..."

  if ! _get_app_repo; then
    log_fail "Download failed :(" && exit 1
  fi

  log_run "Installing app..."

  _install

  _remove_legacy && log_warn "Legacy version removed"

  log_ok "Installed successfully"

  _ensure_path && log_warn "Restart terminal or run: ${BOLD}source ~/.zshrc${NF}"

  _cleanup
}

main "$@"
