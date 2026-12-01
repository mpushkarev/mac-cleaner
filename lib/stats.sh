#!/usr/bin/env bash

STATE_PATH="$HOME/.local/state/$APP_NAME"
STATS_FILE="$STATE_PATH/total-cleaned-kib"

# ==== Internal ====

_stats_format_size() {
  awk -v kib="$1" 'BEGIN {
    if (kib < 1024)
      printf "%.0f KiB", kib
    else if (kib < 1048576)
      printf "%.2f MiB", kib / 1024
    else
      printf "%.2f GiB", kib / 1048576
  }'
}

# ==== Public ====

stats_add_kib() {
  local amount="${1:-}"
  local total=0

  [[ "$amount" =~ ^[0-9]+$ ]] || return 1
  (( amount > 0 )) || return 0

  mkdir -p "$STATE_PATH" || return 1

  if [[ -f "$STATS_FILE" ]]; then
    IFS= read -r total < "$STATS_FILE" || total=0
    [[ "$total" =~ ^[0-9]+$ ]] || return 1
  fi

  total=$((total + amount))
  printf '%s\n' "$total" > "$STATS_FILE"
}

stats_show() {
  local total=0

  if [[ -f "$STATS_FILE" ]]; then
    IFS= read -r total < "$STATS_FILE" || total=0
    [[ "$total" =~ ^[0-9]+$ ]] || return 1
  fi

  log_info "Total cleaned: $(_stats_format_size "$total")"
}
