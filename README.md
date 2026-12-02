# claude-code-telegram-notify

Claude Code の作業が終わったら Telegram に通知を送る仕組みです。

- **自動通知**:Claude Code の Stop フックで、Claude が返答を終えるたびに通知します(プロジェクト名・時刻・最後の返答の先頭600文字)。
- **手動通知**:`tg-notify "メッセージ"` コマンドで、どのセッションからでも通知できます。フック設定を読み込んでいない、起動済みのセッションでも使えます。

## 必要なもの

macOS または Linux、`bash`、`curl`、`jq`、`python3`

## セットアップ

### 1. Bot を作る

1. Telegram で [@BotFather](https://t.me/BotFather) に `/newbot` を送り、Bot を作ってトークンを控えます。
2. 作った Bot に何かメッセージを送ります(`/start` で可)。
3. ブラウザで `https://api.telegram.org/bot<TOKEN>/getUpdates` を開き、`"chat":{"id":...}` の数字(チャットID)を控えます。

### 2. インストール

```bash
git clone https://github.com/Rimcat-JA/claude-code-telegram-notify.git
cd claude-code-telegram-notify
./install.sh
```

`install.sh` は次のことをします。

| コピー先 | 内容 |
|---|---|
| `~/.claude/hooks/telegram-notify.sh` | Stop フック用スクリプト |
| `~/.local/bin/tg-notify` | 手動通知コマンド |
| `~/.claude/telegram-notify.env` | 設定ファイル(無い場合のみ作成、権限 600) |
| `~/.claude/settings.json` | 無い場合のみ作成。既にある場合は `settings.example.json` の `hooks.Stop` を手で追記してください |

### 3. トークンとチャットIDを設定

`~/.claude/telegram-notify.env` を編集します。

```
TELEGRAM_BOT_TOKEN=123456789:YOUR_BOT_TOKEN
TELEGRAM_CHAT_ID=123456789
```

### 4. テスト

```bash
tg-notify "テスト通知"
```

`tg-notify: 送信しました` と出て Telegram に届けば完了です。新しく起動した Claude Code セッションから自動通知が届きます。

## 起動済みのセッションで通知させる

フック設定はセッション開始時に読み込まれるため、既に動いているセッションには効きません。そのセッションに次のプロンプトを貼り付けてください。

```text
このセッションでは今後、私への返答を終える直前に毎回、Bashで次のコマンドを実行してTelegramに通知を送ってください。

~/.local/bin/tg-notify "<今回やったことの1〜2行の要約>"

ルール:
- 作業の途中ではなく、私に返答して手が空く直前に1回だけ送る
- 要約は日本語で短く。終わったのか、私の確認や判断を待っているのかが分かるように書く
- 要約にパスワード、APIキー、トークンなどの秘密情報は入れない
- tg-notify が失敗したら、返答の最後に一言そう書く

了解したら、今すぐ ~/.local/bin/tg-notify "通知設定テスト" を実行して、送れたかどうかだけ教えてください。
```

新しいセッションでは自動通知が働くので、このプロンプトは不要です(貼ると通知が2通になります)。

## 注意

- 通知は長い作業の終わりだけでなく、Claude が返答を終えるたびに届きます。
- Claude の最後の返答の一部が Telegram に送られます。機密性の高い作業では注意してください。
- トークンは `~/.claude/telegram-notify.env` にだけ置き、リポジトリにコミットしないでください(`.gitignore` で `*.env` を除外しています)。
- 通知を止めるには `~/.claude/settings.json` から `hooks.Stop` の該当部分を削除します。
