#!/usr/bin/env bash
# Open WebUI — NVIDIA Sync「Custom」一鍵啟動腳本（本地版）
# 來源：NVIDIA 官方 playbook nvidia/open-webui 的 Step 4 腳本，改了三處（見下方「與官方不同」）
#
# 用法：NVIDIA Sync → 裝置 → Custom → Add New
#   Name: Open WebUI    Port: 12000    勾選 Auto open in browser
#   Launch Script: 整份貼上
#
# 與官方不同：
#   1. 映像用 open-webui:main（不含 Ollama）→ 不另外下載模型，直接用 Sync 已在跑的 Qwen3.8 27B
#   2. 不加 --gpus=all（Open WebUI 本身不需要 GPU，GPU 留給 vLLM）
#   3. 加 --add-host host.docker.internal:host-gateway，讓容器連得到主機上的 vLLM（:18765）
#   模型的網址和 key 不寫在腳本裡，第一次開啟後在網頁的 Admin Settings → Connections 填（GUI）
#
# 回滾：Sync 裡 Open WebUI 右邊的 × 會停掉容器；資料留在 volume「open-webui」。
#      完全移除（會刪資料）：docker rm open-webui && docker volume rm open-webui && docker rmi ghcr.io/open-webui/open-webui:main
set -euo pipefail

NAME="open-webui"
IMAGE="ghcr.io/open-webui/open-webui:main"

cleanup() {
  echo "Signal received; stopping ${NAME}..."
  docker stop "${NAME}" >/dev/null 2>&1 || true
  exit 0
}
trap cleanup INT TERM HUP QUIT EXIT

# Docker 能不能用
if ! docker info >/dev/null 2>&1; then
  echo "Error: Docker daemon not reachable." >&2
  exit 1
fi

if [ -n "$(docker ps -q --filter "name=^${NAME}$" --filter "status=running")" ]; then
  echo "Container ${NAME} is already running."
elif [ -n "$(docker ps -aq --filter "name=^${NAME}$")" ]; then
  echo "Starting existing container ${NAME}..."
  docker start "${NAME}" >/dev/null
else
  # 第一次：建立並啟動（映像不存在時會自動下載，第一次要等幾分鐘）
  echo "Creating and starting ${NAME}..."
  docker run -d -p 12000:8080 \
    --add-host host.docker.internal:host-gateway \
    -e ENABLE_OLLAMA_API=false \
    -v open-webui:/app/backend/data \
    --name "${NAME}" "${IMAGE}" >/dev/null
fi

echo "Running. Press Ctrl+C to stop ${NAME}."
while :; do sleep 86400; done
