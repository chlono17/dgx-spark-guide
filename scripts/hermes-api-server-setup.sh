#!/usr/bin/env bash
# Hermes API server 設定：讓 Open WebUI 能把 Hermes 當成一個「模型」來用
# 在 Spark 上執行（NVIDIA Sync → Terminal），前提：Hermes 已經用官方安裝程式裝好（hermes -z 能回答）
#
# 做什麼：在 ~/.hermes/.env 加上 API server 設定（官方文件的變數名稱）
#   API_SERVER_ENABLED=true
#   API_SERVER_KEY=<隨機產生，存在 ~/.hermes/.env，權限 600>
#   API_SERVER_HOST=<docker0 位址>  → 只有本機的 Docker 容器（Open WebUI）連得到，區網連不到
#   API_SERVER_PORT=8642（官方預設）
# 來源：Hermes 官方文件 user-guide/features/api-server；Open WebUI 官方文件 connect-an-agent/hermes-agent
#
# 回滾：刪掉 ~/.hermes/.env 裡這 4 行（腳本會先備份成 ~/.hermes/.env.bak-<時間>），再重啟 Hermes gateway
set -euo pipefail

ENV_FILE="$HOME/.hermes/.env"
[ -d "$HOME/.hermes" ] || { echo "找不到 ~/.hermes，請先安裝 Hermes" >&2; exit 1; }

# docker0 是 Docker 預設網橋；容器用 host.docker.internal（host-gateway）連到的就是這個位址
DOCKER_IP="$(ip -4 -o addr show docker0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)"
[ -n "$DOCKER_IP" ] || { echo "找不到 docker0 的位址" >&2; exit 1; }

touch "$ENV_FILE"
cp "$ENV_FILE" "$ENV_FILE.bak-$(date +%Y%m%d-%H%M%S)"
chmod 600 "$ENV_FILE"

if grep -q '^API_SERVER_KEY=' "$ENV_FILE"; then
  echo "已經有 API_SERVER_KEY，不覆蓋。"
else
  KEY="$(openssl rand -hex 24)"
  {
    echo "API_SERVER_ENABLED=true"
    echo "API_SERVER_KEY=$KEY"
    echo "API_SERVER_HOST=$DOCKER_IP"
    echo "API_SERVER_PORT=8642"
  } >> "$ENV_FILE"
  echo "已寫入 $ENV_FILE（API server 只綁在 $DOCKER_IP:8642）"
fi

echo
echo "下一步："
echo "1. 重啟 Hermes gateway（系統服務）讓設定生效"
echo "2. Open WebUI → Admin Settings → Connections → ＋"
echo "   URL：http://host.docker.internal:8642/v1"
echo "   Key：執行下面這行，複製輸出的值（不要貼到聊天或截圖裡）"
echo "     grep '^API_SERVER_KEY=' ~/.hermes/.env | cut -d= -f2"
echo "3. 把 Hermes 這個模型設成只有管理者能用（它能在 Spark 上下指令）"
