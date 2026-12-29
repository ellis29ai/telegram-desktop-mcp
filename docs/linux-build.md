# Linux x64 build

## Attribution and license

This Linux build is a derivative of
[k1024k/telegram-desktop-mcp](https://github.com/k1024k/telegram-desktop-mcp),
whose patch series is applied to
[telegramdesktop/tdesktop](https://github.com/telegramdesktop/tdesktop) at
commit `be80088b699f1e9e3f1a1c1f9cc7302d97978441` (Telegram Desktop 7.5.4).
The MCP control-channel patches and Python sidecar come from the k1024k
project. Telegram Desktop comes from the tdesktop project. Ellis's changes
are the Linux GitHub Actions workflow, Linux artifact packaging, this
documentation, and the restricted example profile in `ellis-profile/`.

The complete derivative work is licensed under **GPL-3.0**. See
[`LICENSE`](../LICENSE). Do not remove the upstream attribution or license
notices when redistributing source or binaries.

## GitHub Actions build

Run the **Linux x64 Release build** workflow from the Actions tab
(`workflow_dispatch`), or push a change to
`.github/workflows/linux-build.yml` or `patches/tdesktop/**` on `main`.

The workflow:

1. Checks out this repository without persisted credentials.
2. Checks out `telegramdesktop/tdesktop` at the pinned base commit with
   submodules.
3. Applies all patches in `patches/tdesktop/` with `git am -3` and syncs
   submodules again.
4. Generates the upstream `centos_env` Dockerfile with debug symbols and LTO
   disabled (`DEBUG=` and `LTO=`) so the build fits a standard GitHub-hosted
   runner, then builds it with Docker Buildx and GitHub Actions layer cache.
5. Runs the upstream Linux Docker build in Release mode with auto-update and
   crash reports disabled.
6. Packages `Telegram`, the sidecar (excluding the optional passkey/tdata
   helper scripts and local state), README files, `LICENSE`, and
   `BUILD-INFO.txt` into
   `telegram-desktop-mcp-<version>-linux-x64.tar.gz`.
7. Uploads the tarball and its `.sha256` checksum as a workflow artifact.

All third-party GitHub Actions used by the Linux workflow are pinned to full
commit SHAs.

## Manual build outline

Use the official tdesktop Linux Docker route. In outline:

```bash
git clone --recursive https://github.com/telegramdesktop/tdesktop.git
cd tdesktop
git checkout be80088b699f1e9e3f1a1c1f9cc7302d97978441
git submodule update --init --recursive
git am /path/to/telegram-desktop-mcp/patches/tdesktop/*.patch
git submodule update --init --recursive
./Telegram/build/prepare/linux.sh
docker run --rm \
  --user "$(id -u):$(id -g)" \
  --volume "$PWD:/usr/src/tdesktop" \
  --workdir /usr/src/tdesktop \
  --env CONFIG=Release \
  tdesktop:centos_env \
  /usr/src/tdesktop/Telegram/build/docker/centos_env/build.sh \
    -D TDESKTOP_API_ID=2040 \
    -D TDESKTOP_API_HASH=b18441a1ff607e10a989891a5462e627 \
    -D DESKTOP_APP_DISABLE_AUTOUPDATE=ON \
    -D DESKTOP_APP_DISABLE_CRASH_REPORTS=ON
```

The API ID/hash above are the same public Telegram Desktop application
credentials already present in this repository's Windows release workflow;
they are not a personal account token. Builders who distribute their own
variant should review Telegram's API terms and use their own application
credentials where required.

## Running safely

- Set `TDESKTOP_MCP_PORT` only when the loopback control channel is needed.
- Always set a strong random `TDESKTOP_MCP_TOKEN`; an empty token disables
  authentication for local processes.
- Keep token/config files mode `600` and outside the repository.
- Use a fresh dedicated `-workdir`. Do not copy or import another client's
  `tdata` unless you fully understand that it clones login state.
- Prefer a narrow `TDESKTOP_MCP_ENABLE_TOOLS` allowlist over exposing all
  336 tools. `ellis-profile/` contains a restricted chat/story/media example
  with webhook delivery disabled.
- Verify downloaded artifacts against the published SHA-256 checksum before
  running them.
