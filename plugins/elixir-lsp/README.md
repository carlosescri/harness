# elixir-lsp

Configures [Expert](https://github.com/expert-lsp/expert), the official Elixir language server, so Claude Code can use it for diagnostics, go-to-definition and references in `.ex`, `.exs`, `.eex` and `.heex` files.

## Install

```
/plugin marketplace add carlosescri/harness
/plugin install elixir-lsp@harness
```

The plugin does **not** bundle the language server: the `expert` binary must be in your `PATH`.

- On session start the plugin checks for `expert` and, if it is missing, lets Claude know. That check never touches the network.
- Run `/elixir-lsp:install` to download the latest stable release for your OS and architecture into `~/.local/bin/expert`. The download is verified against the checksums published with the release, and nothing is downloaded until you confirm.
- Already have `expert` (manually, or via mise, asdf or Nix)? The plugin uses it and installing does nothing.

Manual install: download the asset for your platform from the [releases page](https://github.com/expert-lsp/expert/releases), make it executable and put it in your `PATH` as `expert`.

A single global `expert` serves all your projects.

## Updating

Run `/elixir-lsp:update`. It compares the installed version with the latest stable release and, after you confirm, replaces the binary (checksum verified). It only touches the `expert` it installed in `~/.local/bin`; if yours comes from mise, asdf or Nix, update it with that tool.

### Update notice

When Claude Code starts, the plugin looks for a newer release **at most once every 24 hours** (one request to the GitHub releases API, 3 second timeout) and, if there is one, tells Claude so it can offer `/elixir-lsp:update`. Nothing is downloaded or changed without your confirmation. The result is cached in `~/.cache/elixir-lsp/`. This only applies to an `expert` installed by this plugin.

To turn the check off, set `ELIXIR_LSP_NO_UPDATE_CHECK=1` in your environment.

## Troubleshooting

Open `/plugin` and check the **Errors** tab. `Executable not found in $PATH` means `expert` is not installed or `~/.local/bin` is not in your `PATH`.
