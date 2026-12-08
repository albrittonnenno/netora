# Netora 节点运行镜像（免编译）

这个仓库只放构建运行镜像所需的东西，不含节点源码：

- `Dockerfile` —— 基于 `alpine:3.21`，二进制放进 `/app`，以非 root 用户（uid 10001）运行；
- `release/netora-linux-amd64`、`release/netora-linux-arm64` —— 预编译产物；
- `release/SHA256SUMS` —— 产物校验和。

## 构建镜像

```bash
docker buildx build --platform linux/amd64,linux/arm64 \
  -t <镜像仓库>/netora:1.8.0 --push .
```

单架构快速构建：

```bash
docker build -t netora:1.8.0 .
```

## 运行

```bash
docker run -d --name node \
  -p 8080:8080 \
  -v node-data:/data \
  -e NETORA_WEB_PASSPHRASE='<控制台口令>' \
  -e NETORA_TIMEZONE='Asia/Shanghai' \
  netora:1.8.0
```

打开 `http://127.0.0.1:8080/` 即是管理站点。健康检查路径 `/api/health`，平台注入的 `PORT` 会被自动采用。

## 校验产物

```bash
cd release && sha256sum -c SHA256SUMS
```
