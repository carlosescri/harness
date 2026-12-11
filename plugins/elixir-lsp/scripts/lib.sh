# shellcheck shell=bash
# shellcheck disable=SC2034  # variables are consumed by the scripts that source this file
# Shared helpers for the elixir-lsp scripts. Meant to be sourced, not executed.

REPO="expert-lsp/expert"
DEST_DIR="${EXPERT_INSTALL_DIR:-$HOME/.local/bin}"
DEST="$DEST_DIR/expert"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/elixir-lsp"
UPDATE_CACHE="$CACHE_DIR/update-check"

# Run a command with a time limit when `timeout` is available (it is not on stock macOS).
with_timeout() {
  local secs="$1"; shift
  if command -v timeout >/dev/null 2>&1; then timeout "$secs" "$@"; else "$@"; fi
}

# Latest stable release tag (e.g. v0.2.6). Empty output on failure.
latest_tag() {
  curl -fsSL --max-time "${1:-10}" "https://api.github.com/repos/$REPO/releases/latest" 2>/dev/null \
    | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n1
}

# Version reported by an expert binary, without the leading "v". The binary prints
# an Erlang banner first; the version is the last non-empty line.
installed_version() {
  with_timeout 10 "${1:-expert}" --version 2>/dev/null | awk 'NF {l=$0} END {sub(/^v/, "", l); print l}'
}

# True when $1 is strictly newer than $2.
version_gt() {
  [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n1)" = "$1" ]
}
