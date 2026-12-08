# syntax=docker/dockerfile:1
#
# 运行镜像：只打包 release/ 下预编译好的节点二进制。
# 无需 Go 工具链、不拉依赖、不编译源码，构建数秒完成。
#
#   docker build -t <镜像仓库>/netora:1.8.0 .
#   docker buildx build --platform linux/amd64,linux/arm64 \
#     -t <镜像仓库>/netora:1.8.0 --push .

FROM alpine:3.21

# buildx 多架构构建时由 BuildKit 注入；单架构 docker build 默认 amd64。
ARG TARGETARCH=amd64

# ca-certificates：节点访问 HTTPS 目标站点时校验上游证书。
RUN apk add --no-cache ca-certificates tzdata \
 && addgroup -g 10001 -S node \
 && adduser -u 10001 -S -G node -h /app -s /sbin/nologin node \
 && mkdir -p /app /data \
 && chown -R 10001:10001 /app /data

COPY --chown=10001:10001 release/netora-linux-${TARGETARCH} /app/netora
RUN chmod 0755 /app/netora

WORKDIR /app

# 数据目录（SQLite）：必须挂持久卷，否则容器重建即丢账号与统计。
VOLUME ["/data"]

ENV NETORA_DATA_DIR=/data \
    NETORA_LISTEN_HOST=0.0.0.0

# 不设置 NETORA_LISTEN_PORT：平台注入的 PORT 会被自动采用，都没有时回退 8080。
EXPOSE 8080

USER 10001:10001

# 健康检查：/api/health 返回 {"status":"ok",...} 即健康。
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD wget -qO- "http://127.0.0.1:${NETORA_LISTEN_PORT:-${PORT:-8080}}/api/health" >/dev/null 2>&1 || exit 1

ENTRYPOINT ["/app/netora"]
