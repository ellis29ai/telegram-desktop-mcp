#!/usr/bin/env bash
# Start the Linux fork with a fresh, dedicated workdir. Never import or copy
# an existing Telegram Desktop tdata/bridge data directory into this workdir.
set -euo pipefail

INSTALL_DIR="${INSTALL_DIR:-$HOME/workspace/telegram-mcp}"
FORK_BIN="${FORK_BIN:-$INSTALL_DIR/Telegram}"
WORKDIR="${WORKDIR:-$INSTALL_DIR/workdir}"
TOKEN_FILE="${TOKEN_FILE:-$INSTALL_DIR/token}"

[ -x "$FORK_BIN" ] || { echo "Missing executable: $FORK_BIN" >&2; exit 1; }
[ -s "$TOKEN_FILE" ] || { echo "Missing token file: $TOKEN_FILE" >&2; exit 1; }
[ "$(stat -c '%a' "$TOKEN_FILE")" = "600" ] || {
  echo "Token file must have mode 600: $TOKEN_FILE" >&2
  exit 1
}

mkdir -p "$WORKDIR"
export TDESKTOP_MCP_PORT="${TDESKTOP_MCP_PORT:-8797}"
export TDESKTOP_MCP_TOKEN="$(tr -d '\r\n' < "$TOKEN_FILE")"
[ -n "$TDESKTOP_MCP_TOKEN" ] || { echo "Token file is empty" >&2; exit 1; }
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-xcb}"
export DISPLAY="${DISPLAY:-:99}"
exec "$FORK_BIN" -workdir "$WORKDIR" "$@"
