#!/usr/bin/env bash

# ==== Internal ====

_update_git() {
  git -C "$APP_DIR" "$@"
}

# ==== Public ====

get_update() {
  local branch
  local current_commit
  local remote_commit

  log_run "Checking for updates..."

  branch="$(_update_git symbolic-ref --quiet --short HEAD)" || {
    log_fail "Could not determine current branch"
    return 1
  }

  if ! _update_git fetch --quiet origin "$branch" &>/dev/null; then
    log_fail "Could not check for updates"
    return 1
  fi

  current_commit="$(_update_git rev-parse HEAD)" || return 1
  remote_commit="$(_update_git rev-parse FETCH_HEAD)" || return 1

  if [[ "$current_commit" == "$remote_commit" ]]; then
    log_ok "Already up to date"
    return 0
  fi

  log_run "Updating..."

  if ! _update_git reset --hard "$remote_commit" &>/dev/null; then
    log_fail "Update failed"
    return 1
  fi

  if ! _update_git clean -fdx &>/dev/null; then
    log_fail "Could not remove local files"
    return 1
  fi

  log_ok "Updated successfully"
}
