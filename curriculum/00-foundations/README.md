# 阶段 0：基础与实验环境

建议时间：2 周。实验入口：[`labs/00-environment`](../../labs/00-environment/README.md)。

## 第一周任务

### Day 1：建立 Linux 基线

先在 Linux 终端进入仓库目录：

```bash
make doctor | tee notes/environment-baseline.txt
```

如果必需工具尚未安装：

```bash
make bootstrap
# Debian/Ubuntu 确认计划后：
./scripts/bootstrap-linux.sh --install
```

安装脚本将当前用户加入 `docker` 组后，需要注销并重新登录。重新登录后再次执行基线检查。

理解并能解释：Linux 发行版、内核版本、CPU 架构、Shell、PATH、包管理器、systemd、客户端与守护进程。

### Day 2：进程与信号

- 使用 `ps`, `pgrep`, `kill`, `lsof` 观察一个 Python HTTP 服务；
- 分别发送 `SIGTERM` 和 `SIGKILL`，比较行为；
- 写下为什么 Kubernetes 更偏好先发送 `SIGTERM`。

```bash
python3 -m http.server 8080
lsof -nP -iTCP:8080 -sTCP:LISTEN
curl -v http://127.0.0.1:8080/
```

### Day 3：DNS、TCP 与 HTTP

- 使用 `dig`/`nslookup` 查看域名解析；
- 使用 `curl -v` 识别 DNS、连接、TLS、请求和响应阶段；
- 画出客户端、DNS、路由器、服务端之间的数据流。

### Day 4：声明式系统

阅读 `labs/00-environment/kind-config.yaml`，说明：

- 文件描述的是动作还是期望状态？
- 谁负责把现实状态收敛到期望状态？
- 重复执行为什么应该安全？

### Day 5：本地 Kubernetes

安装工具后：

```bash
make cluster-up
make verify
kubectl get nodes -o wide
kubectl get pods -A
```

然后故意删除一个 CoreDNS Pod，观察控制器是否重建它。记录删除前后的 Pod UID。

## 第一周验收问题

1. 程序、进程、容器和 Pod 有何不同？
2. `localhost`、`127.0.0.1` 和 `0.0.0.0` 各表示什么？
3. TCP 连接为何不能只用“端口号”唯一标识？
4. 声明式 API 的优势和代价是什么？
5. 删除 Pod 后它为何有时会重建、有时不会？

答案不要复制定义，要结合亲手观察到的命令输出。

## 第二周交付物

- 一张 HTTP 请求链路图；
- 一份不超过两页的 Linux/网络排障速查表；
- 一篇“控制循环如何工作”的 500 字说明；
- 一次 CoreDNS 故障与恢复记录。
