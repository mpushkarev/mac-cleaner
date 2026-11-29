#!/usr/bin/env bash

source "$APP_DIR/lib/paths.sh"
source "$APP_DIR/lib/stats.sh"

# ==== Internal ====

_cleaner_remove() (
  # Convert escaped spaces to actual spaces
  local path="${1//\\ / }"
  local IFS=''
  local -a targets=()

  # Expand glob patterns
  shopt -s nullglob
  targets=( $path )

  # No matches
  ((${#targets[@]} == 0)) && return 0

  rm -rf -- "${targets[@]}" 2>/dev/null
)

_cleaner_free_kib() {
  local free

  free="$(df -k "$HOME" | awk 'END {print $4}')" || return 1
  [[ "$free" =~ ^[0-9]+$ ]] || return 1

  printf '%s\n' "$free"
}

_cleaner_format_size() {
  local kib="$1"

  if ((kib < 1024)); then
    printf '%s KiB' "$kib"
  elif ((kib < 1048576)); then
    printf '%s MiB' "$(echo "scale=2; $kib / 1024" | bc)"
  else
    printf '%s GiB' "$(echo "scale=2; $kib / 1048576" | bc)"
  fi
}

_cleaner_run() {
  local free_before
  local free_after
  local freed_kib
  local path
  local failed=0

  free_before="$(_cleaner_free_kib)" || return 1

  for path in "${CLEANUP_PATHS[@]}"; do
    if ! _cleaner_remove "$path"; then
      failed=1
    fi
  done

  free_after="$(_cleaner_free_kib)" || return 1

  freed_kib=$((free_after - free_before))

  if ((freed_kib <= 0)); then
    log_info "Nothing to clean, no disk space freed"
  else
    stats_add_kib "$freed_kib" || log_warn "Could not update lifetime statistics"
    log_ok "Freed $(_cleaner_format_size "$freed_kib")"
  fi

  return "$failed"
}

# ==== Public ====

cleaner_soft() {
  paths_soft || return 1

  log_run "Starting soft cleanup..."
  _cleaner_run
}

cleaner_purge() {
  paths_purge || return 1

  log_run "Starting purge cleanup..."
  _cleaner_run
}
