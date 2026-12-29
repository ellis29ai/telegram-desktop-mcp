# Telegram Desktop MCP — Linux x64 (7.5.4)

Upstream [k1024k/telegram-desktop-mcp](https://github.com/k1024k/telegram-desktop-mcp)
only ships a Windows build. If you are on Linux and were about to build
Telegram Desktop from source yourself just to get the MCP control channel,
this release is for you: a ready-to-run Linux x64 binary, built in the open
on GitHub Actions from the pinned upstream patches.

## Install

1. Download `telegram-desktop-mcp-7.5.4-linux-x64.tar.gz` and its
   `.sha256` file below, then verify:
   `sha256sum -c telegram-desktop-mcp-7.5.4-linux-x64.tar.gz.sha256`
2. Extract: `tar -xzf telegram-desktop-mcp-7.5.4-linux-x64.tar.gz`
3. Set a strong token and start the client (the control channel only
   listens on 127.0.0.1, but an empty token means no authentication —
   never run it that way):
   ```bash
   export TDESKTOP_MCP_PORT=8797
   export TDESKTOP_MCP_TOKEN="$(openssl rand -hex 32)"
   ./telegram-desktop-mcp-linux-x64/Telegram -workdir "$HOME/.telegram-mcp"
   ```
4. Run the MCP sidecar (Python 3.11+, standard library only) and point
   your MCP client at it:
   ```bash
   TDESKTOP_CONTROL_URL=http://127.0.0.1:8797/control \
   TDESKTOP_MCP_TOKEN="$TDESKTOP_MCP_TOKEN" \
   python3 telegram-desktop-mcp-linux-x64/sidecar/telegram_mcp_server.py
   ```

Use a fresh, dedicated `-workdir`. Do not copy an existing Telegram
Desktop `tdata` folder into it, and review the tool profile you enable —
the full profile exposes account-level commands. A restricted allowlist
example is in `ellis-profile/` in this repository.

## What this build is

- Telegram Desktop 7.5.4 (`telegramdesktop/tdesktop` @
  `be80088b699f1e9e3f1a1c1f9cc7302d97978441`) with the 30 patches from
  k1024k/telegram-desktop-mcp applied unchanged, except the `cmake`
  submodule pointer from patch 0001, which references a commit that does
  not exist upstream; the base `cmake` submodule is kept instead.
- Built with the official `centos_env` Docker route on GitHub Actions;
  the workflow is `.github/workflows/linux-build.yml` in this repository,
  so you can rebuild it yourself and compare.
- Auto-update and crash reports are disabled in this build.
- The optional `passkey_soft.py` / `tdata_tamper.py` helper scripts are
  removed from the tarball.

## Thanks and license

Thanks to [k1024k](https://github.com/k1024k) for the MCP control-channel
patches and sidecar, and to the
[Telegram Desktop](https://github.com/telegramdesktop/tdesktop) team for
the client. This is a derivative work distributed under GPL-3.0, same as
upstream. Not affiliated with or endorsed by Telegram.
