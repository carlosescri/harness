#!/usr/bin/env bash
# SessionStart check.
# - expert missing: tell Claude how to get it (no network, no writes).
# - expert installed by this plugin: at most once a day, look for a newer release and tell
#   Claude about it. Set ELIXIR_LSP_NO_UPDATE_CHECK=1 to disable that network call.
set -u

# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

path="$(command -v expert || true)"

if [ -z "$path" ]; then
  echo "The elixir-lsp plugin is enabled but the \`expert\` binary was not found in PATH, so Elixir LSP features are unavailable. If the user wants them, suggest running /elixir-lsp:install."
  exit 0
fi

[ -z "${ELIXIR_LSP_NO_UPDATE_CHECK:-}" ] || exit 0
[ "$path" = "$DEST" ] || exit 0   # only binaries installed by this plugin

# The cache holds "<installed> <latest>" and is refreshed at most every 24 hours.
if [ -z "$(find "$UPDATE_CACHE" -mmin -1440 2>/dev/null)" ]; then
  latest="$(latest_tag 3)"
  current="$(installed_version "$path")"
  mkdir -p "$CACHE_DIR" 2>/dev/null || exit 0
  # On failure the cache still records the attempt, so the next try is tomorrow.
  printf '%s %s\n' "${current:-}" "${latest#v}" > "$UPDATE_CACHE" 2>/dev/null || exit 0
fi

read -r current latest < "$UPDATE_CACHE" 2>/dev/null || exit 0
if [ -n "${current:-}" ] && [ -n "${latest:-}" ] && version_gt "$latest" "$current"; then
  echo "A newer Expert (Elixir language server) is available: installed $current, latest $latest. Mention it to the user once and offer to run /elixir-lsp:update."
fi
