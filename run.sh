#!/usr/bin/env bash
# InkCut — 阿羅剪記：Ubuntu 一鍵啟動
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v python3 >/dev/null; then
  echo "缺少 python3：sudo apt install python3 python3-venv" >&2; exit 1
fi
if ! command -v ffmpeg >/dev/null; then
  echo "⚠ 缺少 FFmpeg（匯出需要）：sudo apt install ffmpeg" >&2
fi
if ! fc-list 2>/dev/null | grep -qi "cjk"; then
  echo "⚠ 建議安裝中文字型（字幕需要）：sudo apt install fonts-noto-cjk" >&2
fi

if [ ! -d .venv ]; then
  echo "建立虛擬環境…"
  python3 -m venv .venv
fi
./.venv/bin/pip install -q -r requirements.txt

PORT="${PORT:-8765}"
URL="http://127.0.0.1:${PORT}"
( sleep 1.5; command -v xdg-open >/dev/null && xdg-open "$URL" >/dev/null 2>&1 || true ) &
echo "InkCut → $URL （Ctrl+C 結束）"
exec ./.venv/bin/python -m server.app --port "$PORT" "$@"
