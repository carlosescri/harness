#!/usr/bin/env bash
# SessionStart check: stay silent if Expert is on PATH, otherwise tell Claude how to get it.
# No network access and no writes: detection only.
set -u

if command -v expert >/dev/null 2>&1; then
  exit 0
fi

echo "The elixir-lsp plugin is enabled but the \`expert\` binary was not found in PATH, so Elixir LSP features are unavailable. If the user wants them, suggest running /elixir-lsp:install."
