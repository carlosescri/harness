---
description: Install the Expert Elixir language server (latest stable release) into ~/.local/bin
argument-hint: "[version-tag]"
allowed-tools: Bash
---

Install Expert, the Elixir language server, for the user.

1. Check whether `expert` is already available with `command -v expert`. If it is, tell the user where it is and which version (`expert --version` if supported), and suggest `/elixir-lsp:update` if it was installed by this plugin. Only replace it with the official release in `~/.local/bin` if they explicitly ask for that.
2. If it is not installed, or they agreed to replace it, tell the user what will happen (download the release asset for their OS and architecture from https://github.com/expert-lsp/expert/releases, verify its SHA-256 checksum, install it as `~/.local/bin/expert`) and ask for confirmation. Do not download anything before they confirm.
3. After confirmation, run the installer. If replacing an existing binary, prefix the command with `EXPERT_FORCE=1`:

   ```
   "${CLAUDE_PLUGIN_ROOT}/scripts/install-expert.sh" install $ARGUMENTS
   ```

   `$ARGUMENTS` is an optional release tag such as `v0.2.6`; empty means the latest stable release.
4. Report the result. If the script says `~/.local/bin` is not in `PATH`, tell the user to add it. Remind them to restart Claude Code (or run `/reload-plugins`) so the language server starts.
