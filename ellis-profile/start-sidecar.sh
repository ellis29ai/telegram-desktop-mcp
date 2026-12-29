#!/usr/bin/env bash
# Start the restricted Ellis MCP sidecar over stdio. Webhook delivery is
# deliberately disabled; use get_events/wait_for_events instead.
set -euo pipefail

INSTALL_DIR="${INSTALL_DIR:-$HOME/workspace/telegram-mcp}"
ENV_FILE="${ENV_FILE:-$INSTALL_DIR/sidecar.env}"
SIDECAR="${SIDECAR:-$INSTALL_DIR/sidecar/telegram_mcp_server.py}"

[ -f "$ENV_FILE" ] || { echo "Missing sidecar env: $ENV_FILE" >&2; exit 1; }
[ "$(stat -c '%a' "$ENV_FILE")" = "600" ] || {
  echo "Sidecar env must have mode 600: $ENV_FILE" >&2
  exit 1
}
[ -f "$SIDECAR" ] || { echo "Missing sidecar: $SIDECAR" >&2; exit 1; }

set -a
# shellcheck disable=SC1090
. "$ENV_FILE"
set +a
unset TDESKTOP_MCP_WEBHOOK_URL TDESKTOP_MCP_WEBHOOK_TOKEN \
  TDESKTOP_MCP_WEBHOOK_SECRET TDESKTOP_MCP_WEBHOOK_EVENTS
[ "${TDESKTOP_MCP_PROFILE:-}" = "chat" ] || {
  echo "Refusing to start: TDESKTOP_MCP_PROFILE must be chat" >&2
  exit 1
}
[ -n "${TDESKTOP_MCP_ENABLE_TOOLS:-}" ] || {
  echo "Refusing to start: allowlist is empty" >&2
  exit 1
}
[ -n "${TDESKTOP_MCP_TOKEN:-}" ] && \
  [ "$TDESKTOP_MCP_TOKEN" != "CHANGE_ME_STRONG_RANDOM_32_BYTES" ] || {
  echo "Refusing to start: token is unset or still the example value" >&2
  exit 1
}
exec python3 "$SIDECAR" "$@"
