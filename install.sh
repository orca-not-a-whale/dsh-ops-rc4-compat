#!/usr/bin/env bash
# dsh-ops-rc4-compat · install dsh-ops 0.5.9 from the GitHub Release (macOS / Linux)
# usage: bash install.sh   |   MIRROR=https://gh-proxy.com/ bash install.sh   |   DRY_RUN=1 bash install.sh
set -euo pipefail

VERSION="0.5.9"
SHA="19c8c13585387edc26cfa45d905d8e173210024ed8b9a8a7f4e1752ccd83e7cb"
URL="https://github.com/T-Auto/dsh-ops/releases/download/v${VERSION}/dsh-ops-${VERSION}.tgz"
PROFILE="${PROFILE:-desktop}"
MIRROR="${MIRROR:-}"
DSH_CLI="${DSH_CLI:-}"
FILE="${FILE:-}"

if [ -z "$DSH_CLI" ]; then
  DSH_CLI="$(command -v dsh || true)"
fi
if [ -z "$DSH_CLI" ] || [ ! -x "$DSH_CLI" ]; then
  echo "找不到 DSH CLI。请设置 DSH_CLI=/path/to/dsh 再跑。" >&2
  exit 1
fi
echo "DSH CLI    : $DSH_CLI"
echo "DSH version: $("$DSH_CLI" --version 2>&1 | head -1)"

VENDOR="$HOME/.dsh/dsh-ops-vendor"
mkdir -p "$VENDOR"
TGZ="$VENDOR/dsh-ops-${VERSION}.tgz"

if [ -n "$FILE" ]; then
  cp -f "$FILE" "$TGZ"
  echo "使用本地文件: $FILE"
elif [ -f "$TGZ" ]; then
  echo "已有缓存: $TGZ"
else
  DL="$URL"
  if [ -n "$MIRROR" ]; then DL="${MIRROR%/}/$URL"; fi
  echo "下载: $DL"
  curl -fL --retry 3 --retry-delay 2 --connect-timeout 20 --max-time 600 -o "$TGZ" "$DL"
fi

if command -v sha256sum >/dev/null 2>&1; then
  H="$(sha256sum "$TGZ" | awk '{print $1}')"
else
  H="$(shasum -a 256 "$TGZ" | awk '{print $1}')"
fi
if [ "$H" != "$SHA" ]; then
  rm -f "$TGZ"
  echo "SHA256 不匹配！（坏文件已删，重跑会重新下载）" >&2
  echo "  得到: $H" >&2
  echo "  期望: $SHA" >&2
  exit 1
fi
echo "SHA256 ✓ $H"

if [ "${DRY_RUN:-}" = "1" ]; then
  echo "DRY_RUN=1: 未安装。tarball 在 $TGZ"
  exit 0
fi

echo
echo "[1/2] 卸掉旧版 dsh-ops（如果装过）..."
"$DSH_CLI" plugin --profile "$PROFILE" remove dsh-ops >/dev/null 2>&1 || true
echo "[2/2] 安装 dsh-ops@${VERSION}（本地 tarball）..."
"$DSH_CLI" plugin --profile "$PROFILE" add "$TGZ"

echo
echo "--- dsh plugin why dsh-ops ---"
"$DSH_CLI" plugin --profile "$PROFILE" why dsh-ops || true
echo
echo "完成。重启 DeepSeek Harness 让插件生效。"
