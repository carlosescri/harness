#!/usr/bin/env bash
# Installs the Expert (Elixir language server) release binary into ~/.local/bin.
# Usage: install-expert.sh [version-tag]   (default: latest stable release)
# Set EXPERT_INSTALL_DIR to override the target directory.
set -euo pipefail

REPO="expert-lsp/expert"
DEST_DIR="${EXPERT_INSTALL_DIR:-$HOME/.local/bin}"
DEST="$DEST_DIR/expert"
VERSION="${1:-}"

existing="$(command -v expert || true)"
if [ -n "$existing" ] && [ "${EXPERT_FORCE:-0}" != "1" ]; then
  echo "expert is already installed at $existing"
  echo "Re-run with EXPERT_FORCE=1 to replace it with $DEST."
  exit 0
fi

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

if [ -z "$VERSION" ]; then
  VERSION="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" \
    | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n1)"
  [ -n "$VERSION" ] || { echo "Could not determine the latest release" >&2; exit 1; }
fi

base="https://github.com/$REPO/releases/download/$VERSION"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading $asset ($VERSION)..."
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
echo "Installed expert $VERSION to $DEST"

case ":$PATH:" in
  *":$DEST_DIR:"*) ;;
  *) echo "NOTE: $DEST_DIR is not in your PATH. Add it so Claude Code can find expert." ;;
esac
echo "Restart Claude Code (or run /reload-plugins) to start the language server."
