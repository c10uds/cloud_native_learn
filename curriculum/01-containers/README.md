# 阶段 1：容器原理与工程化

建议时间：3 周。实验入口：[`labs/01-containers`](../../labs/01-containers/README.md)。

## 学习顺序

1. 进程、namespaces、cgroups、capabilities；
2. OCI 镜像、分层、content-addressable storage；
3. Dockerfile、多阶段构建和缓存；
4. PID 1、信号、优雅退出和健康检查；
5. 非 root、只读文件系统、资源限制、SBOM 与扫描。

## 必须提交的证据

- [ ] 应用测试与 smoke test 输出；
- [ ] 镜像 history/inspect 分析；
- [ ] SIGTERM 与 OOM 实验；
- [ ] 扫描报告和漏洞分类；
- [ ] “容器不是轻量虚拟机”的机制说明。

晋级前完成实验 README 中的 Explain / Build / Break-Fix / Operate 验收。
