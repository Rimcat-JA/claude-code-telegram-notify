#!/bin/bash
# Claude Code の Stop フックから呼ばれ、Telegram に完了通知を送る。
# 設定: ~/.claude/telegram-notify.env に
#   TELEGRAM_BOT_TOKEN=xxxx
#   TELEGRAM_CHAT_ID=yyyy
# を書いておく。

CONF="$HOME/.claude/telegram-notify.env"
[ -f "$CONF" ] && . "$CONF"

if [ -z "$TELEGRAM_BOT_TOKEN" ] || [ -z "$TELEGRAM_CHAT_ID" ]; then
  echo "telegram-notify: TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID が未設定です ($CONF)" >&2
  exit 0
fi

INPUT="$(cat)"
CWD="$(printf '%s' "$INPUT" | jq -r '.cwd // empty' 2>/dev/null)"
LAST="$(printf '%s' "$INPUT" | jq -r '.last_assistant_message // empty' 2>/dev/null)"
PROJECT="$(basename "${CWD:-$PWD}")"

# 最後の返答は長すぎないよう 600 文字に切り詰める
if [ -n "$LAST" ]; then
  LAST="$(printf '%s' "$LAST" | python3 -c 'import sys; s=sys.stdin.read().strip(); print(s[:600] + ("…" if len(s) > 600 else ""))')"
fi

TEXT="✅ Claude Code の作業が終わりました
📁 ${PROJECT}
🕒 $(date '+%Y-%m-%d %H:%M:%S')"
[ -n "$LAST" ] && TEXT="${TEXT}

${LAST}"

curl -s -m 10 -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
  --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
  --data-urlencode "text=${TEXT}" \
  -o /dev/null -w '%{http_code}\n'
