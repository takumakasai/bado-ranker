#!/bin/bash
set -e

# サーバー起動時に残ったPIDファイルを削除
if [ -f /app/tmp/pids/server.pid ]; then
  rm -f /app/tmp/pids/server.pid
fi

# DBが未作成ならcreate、未マイグレーションならmigrateを実行
bin/rails db:prepare

exec "$@"
