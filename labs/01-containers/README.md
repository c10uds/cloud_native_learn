# Lab 01：容器原理与工程化

## 目标

构建一个只依赖 Go 标准库的 HTTP API，并训练：

- 多阶段镜像构建；
- 非 root 运行和只读根文件系统；
- PID 1、SIGTERM 与优雅退出；
- 健康检查、配置注入和资源限制；
- 镜像分层、缓存、日志与基础指标。

## 应用端点

| 路径 | 用途 |
|---|---|
| `/` | JSON 响应和请求 ID |
| `/healthz` | 存活检查 |
| `/readyz` | 就绪检查 |
| `/metrics` | Prometheus 文本指标 |
| `/work?ms=200` | 模拟延迟 |

## 运行

```bash
cd labs/01-containers
make test
make image
make run
make smoke
```

或者使用 Compose：

```bash
docker compose up --build
curl http://127.0.0.1:8080/
docker compose down
```

## 检查镜像

```bash
docker image inspect cloud-native-demo:v1
docker history cloud-native-demo:v1
docker inspect cloud-native-demo --format '{{.Config.User}}'
```

## 故障挑战

1. 把容器内监听地址改成 `127.0.0.1`，解释端口映射后为何仍访问不到；
2. 使用极小内存限制运行并观察退出原因；
3. 执行 `docker stop`，从日志确认应用收到 SIGTERM；
4. 临时删除 CA 证书，分析 HTTPS 客户端会出现什么问题；
5. 比较修改 `go.mod` 和修改 `main.go` 对构建缓存的影响。

## TODO(student)

- [ ] 为 `/readyz` 增加一个可控的依赖状态；
- [ ] 增加最大请求体限制；
- [ ] 写下 `ENTRYPOINT` 与 `CMD` 的区别；
- [ ] 为镜像生成 SBOM 并记录工具与输出；
- [ ] 扫描镜像，并区分基础镜像漏洞与应用漏洞。

## 验收

- [ ] `make test` 和 `make smoke` 通过；
- [ ] 容器使用非 root 用户；
- [ ] 根文件系统可设置为只读；
- [ ] 停止容器时有明确的优雅退出日志；
- [ ] 能解释 namespaces、cgroups、镜像和容器运行时之间的关系。
