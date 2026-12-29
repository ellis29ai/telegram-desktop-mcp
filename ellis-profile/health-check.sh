#!/usr/bin/env bash
# Check the fork's loopback control channel without logging in or sending data.
set -euo pipefail

INSTALL_DIR="${INSTALL_DIR:-$HOME/workspace/telegram-mcp}"
PORT_FILE="${PORT_FILE:-$INSTALL_DIR/workdir/control_server.json}"
[ -f "$PORT_FILE" ] || { echo "Missing port file: $PORT_FILE" >&2; exit 1; }
PORT="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["port"])' "$PORT_FILE")"
curl --fail --silent --show-error --max-time 5 "http://127.0.0.1:${PORT}/health"
echo
