#!/usr/bin/env bash

# ==== Colors ====
BOLD=$'\033[1m'
RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
BLUE=$'\033[0;34m'
CYAN=$'\033[0;36m'
GRAY=$'\033[0;90m'
NOFORMAT=$'\033[0m'

# ==== Colorful Log Tags ====
log_run()   { echo -e "${GRAY}▐${NOFORMAT} $*"; }
log_ok()    { echo -e "${GREEN}▐${NOFORMAT} $*"; }
log_info()  { echo -e "${BLUE}▐${NOFORMAT} $*"; }
log_warn()  { echo -e "${YELLOW}▐${NOFORMAT} $*"; }
log_err()   { echo -e "${RED}▐${NOFORMAT} $*" >&2; }
log_fail()  { echo -e "${RED}▐${NOFORMAT} $*" >&2; }
