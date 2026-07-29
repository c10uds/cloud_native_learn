# 阶段 5：网络、安全与供应链

建议时间：5 周。实验入口：[`labs/05-networking-security`](../../labs/05-networking-security/README.md)。

## 学习顺序

1. Pod 网络、CNI、Service、DNS 和入口流量；
2. NetworkPolicy 与默认拒绝；
3. ServiceAccount、RBAC 和最小权限；
4. Pod Security、SecurityContext、seccomp、capabilities；
5. Secret 生命周期、SBOM、扫描、签名和准入策略。

## 必须提交的证据

- [ ] Cilium 实验集群和网络数据流图；
- [ ] 允许/拒绝通信验证；
- [ ] `kubectl auth can-i` 权限矩阵；
- [ ] Restricted 工作负载；
- [ ] 供应链威胁与缓解说明。
