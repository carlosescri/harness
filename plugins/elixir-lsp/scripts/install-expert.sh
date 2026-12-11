#!/usr/bin/env bash
# Installs, checks or updates the Expert (Elixir language server) release binary.
#
# Usage: install-expert.sh [install|update|check] [version-tag]
#   install  (default) install into ~/.local/bin unless an expert is already on PATH
#   check    print the install status, change nothing
#   update   replace the managed binary when a newer release exists
# version-tag defaults to the latest stable release. Set EXPERT_INSTALL_DIR to change
# the target directory and EXPERT_FORCE=1 to let `install` replace an existing expert.
set -euo pipefail

# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

mode=install
case "${1:-}" in
  install|update|check) mode="$1"; shift ;;
esac
VERSION="${1:-}"

download_and_install() {
  local tag="$1" os arch asset base expected actual
  case "$(uname -s)" in
    Linux)  os=linux ;;
    Darwin) os=darwin ;;
    *) echo "Unsupported OS: $(uname -s). See https://github.com/$REPO/releases" >&2; exit 1 ;;
  esac
  case "$(uname -m)" in
    x86_64|amd64)  arch=amd64 ;;
    arm64|aarch64) arch=arm64 ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
  esac
  asset="expert_${os}_${arch}"
  base="https://github.com/$REPO/releases/download/$tag"
  tmp="$(mktemp -d)"
  trap 'rm -rf "${tmp:-}"' EXIT

  echo "Downloading $asset ($tag)..."
  curl -fsSL -o "$tmp/$asset" "$base/$asset"
  curl -fsSL -o "$tmp/expert_checksums.txt" "$base/expert_checksums.txt"

  expected="$(awk -v f="./$asset" '$2 == f {print $1}' "$tmp/expert_checksums.txt")"
  [ -n "$expected" ] || { echo "No checksum found for $asset" >&2; exit 1; }
  if command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "$tmp/$asset" | awk '{print $1}')"
  else
    actual="$(shasum -a 256 "$tmp/$asset" | awk '{print $1}')"
  fi
  [ "$expected" = "$actual" ] || { echo "Checksum mismatch for $asset" >&2; exit 1; }

  mkdir -p "$DEST_DIR"
  install -m 0755 "$tmp/$asset" "$DEST"
  rm -f "$UPDATE_CACHE"
  echo "Installed expert $tag to $DEST"

  case ":$PATH:" in
    *":$DEST_DIR:"*) ;;
    *) echo "NOTE: $DEST_DIR is not in your PATH. Add it so Claude Code can find expert." ;;
  esac
  echo "Restart Claude Code (or run /reload-plugins) to start the language server."
}

existing="$(command -v expert || true)"

case "$mode" in
  install)
    if [ -n "$existing" ] && [ "${EXPERT_FORCE:-0}" != "1" ]; then
      echo "expert is already installed at $existing"
      echo "Use /elixir-lsp:update to update it, or re-run with EXPERT_FORCE=1 to replace it with $DEST."
      exit 0
    fi
    [ -n "$VERSION" ] || VERSION="$(latest_tag)"
    [ -n "$VERSION" ] || { echo "Could not determine the latest release" >&2; exit 1; }
    download_and_install "$VERSION"
    ;;

  check|update)
    if [ -z "$existing" ]; then
      echo "status: not-installed"
      [ "$mode" = check ] || echo "Nothing to update. Run /elixir-lsp:install first."
      exit 0
    fi
    current="$(installed_version "$existing")"
    if [ "$existing" != "$DEST" ]; then
      echo "status: unmanaged path=$existing version=${current:-unknown}"
      echo "This expert was not installed by the plugin; update it with the tool that installed it."
      exit 0
    fi
    [ -n "$VERSION" ] || VERSION="$(latest_tag)"
    if [ -z "$VERSION" ]; then
      echo "status: unknown installed=${current:-unknown}"
      echo "Could not determine the latest release (offline or rate limited)." >&2
      exit 1
    fi
    latest="${VERSION#v}"
    if [ "$current" = "$latest" ]; then
      echo "status: up-to-date version=$current"
    elif [ -n "$current" ] && ! version_gt "$latest" "$current"; then
      echo "status: ahead installed=$current latest=$latest"
    else
      echo "status: update-available installed=${current:-unknown} latest=$latest"
      [ "$mode" = check ] || download_and_install "$VERSION"
    fi
    ;;
esac
