# Cloud Run 用のコンテナ定義（Render は render.yaml を使うので影響なし）
FROM python:3.12-slim

# ログをすぐに出力する
ENV PYTHONUNBUFFERED=1

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY fetch_nowcast.py route.py server.py ./
COPY webapp ./webapp

# 管理者権限を持たないユーザーで動かす
USER nobody

# PORT は Cloud Run が自動で設定する（server.py が読み取り、0.0.0.0 で待ち受ける）
CMD ["python", "server.py"]
