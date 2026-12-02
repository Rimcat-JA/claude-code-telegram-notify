#!/bin/bash
# スクリプトを ~/.claude/hooks と ~/.local/bin にコピーする。
# settings.json は上書きしない(既存の設定を壊さないため)。
set -e
cd "$(dirname "$0")"
mkdir -p ~/.claude/hooks ~/.local/bin
install -m 755 hooks/telegram-notify.sh ~/.claude/hooks/telegram-notify.sh
install -m 755 bin/tg-notify ~/.local/bin/tg-notify
if [ ! -f ~/.claude/telegram-notify.env ]; then
  install -m 600 telegram-notify.env.example ~/.claude/telegram-notify.env
  echo "~/.claude/telegram-notify.env を作りました。トークンとチャットIDを書き込んでください。"
fi
if [ ! -f ~/.claude/settings.json ]; then
  cp settings.example.json ~/.claude/settings.json
  echo "~/.claude/settings.json を作りました(Stopフック登録済み)。"
else
  echo "~/.claude/settings.json は既にあります。settings.example.json の hooks.Stop を手で追記してください。"
fi
echo "完了"
