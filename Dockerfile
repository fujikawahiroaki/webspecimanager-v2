# マルチステージビルド

# フロントエンド
FROM node:22-alpine as frontend-builder
WORKDIR /app/frontend
COPY frontend/package.json frontend/yarn.lock ./
RUN yarn install --frozen-lockfile
COPY frontend ./
RUN yarn build

# バックエンド
FROM crystallang/crystal:latest-alpine as backend-builder
WORKDIR /app/backend
RUN apk add --no-cache build-base libxml2-dev yaml-dev gmp-dev openssl-dev
COPY backend/shard.yml backend/shard.lock ./
RUN shards install --production
COPY backend ./
# スタティックリンクでビルド (依存関係をバイナリに含める)
RUN shards build --release --static --no-debug

# 実稼働用ビルド
FROM alpine:latest
WORKDIR /app

# Nginxと実行用ライブラリ
RUN apk add --no-cache nginx pcre libevent gmp libxml2 libyaml tzdata

# Nginx設定
COPY backend/nginx.conf /etc/nginx/nginx.conf

# 成果物のコピー
COPY --from=frontend-builder /app/frontend/dist /app/public
COPY --from=backend-builder /app/backend/bin/server /app/server

# 起動スクリプト
RUN echo '#!/bin/sh' > /app/entrypoint.sh && \
    echo 'nginx' >> /app/entrypoint.sh && \
    echo 'exec /app/server' >> /app/entrypoint.sh && \
    chmod +x /app/entrypoint.sh

EXPOSE 80
CMD ["/app/entrypoint.sh"]
