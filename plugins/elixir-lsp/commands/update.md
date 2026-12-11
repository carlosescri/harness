---
description: Update the Expert Elixir language server to the latest stable release
argument-hint: "[version-tag]"
allowed-tools: Bash
---

Update Expert, the Elixir language server, for the user.

1. Check the current state (this changes nothing and only reads the release list from GitHub):

   ```
   "${CLAUDE_PLUGIN_ROOT}/scripts/install-expert.sh" check $ARGUMENTS
   ```

   `$ARGUMENTS` is an optional release tag such as `v0.2.6`; empty means the latest stable release. Read the `status:` line:
   - `not-installed`: tell the user and suggest `/elixir-lsp:install`. Stop.
   - `unmanaged`: expert was not installed by this plugin (mise, asdf, Nix, manual...). Tell the user to update it with the tool that installed it. Stop.
   - `up-to-date`: say so, with the version. Stop.
   - `ahead`: the installed version is newer than the requested release; say so and stop.
   - `unknown`: the latest release could not be determined (offline or rate limited); report it and stop.
   - `update-available`: continue.
2. Tell the user the installed and the latest version and ask for confirmation to replace `~/.local/bin/expert`. Do not download anything before they confirm.
3. After confirmation, run:

   ```
   "${CLAUDE_PLUGIN_ROOT}/scripts/install-expert.sh" update $ARGUMENTS
   ```

4. Report the result and remind the user to restart Claude Code (or run `/reload-plugins`) so the language server restarts with the new binary.
