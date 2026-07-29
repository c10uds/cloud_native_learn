# Project 08：生产风格云原生综合项目

这是最终项目的**完整骨架**，不是完整答案。你需要基于 00～07 的实验逐步填充 TODO，并通过证据证明系统可交付、可观测、可保护、可恢复。

## 场景

建设一个“小型订单平台”，至少包含：

- Web 入口；
- API 服务；
- 异步 worker；
- 一个有状态组件；
- GitOps 多环境交付；
- metrics、logs、traces；
- SLO、告警和 Runbook；
- RBAC、NetworkPolicy、Secret 与供应链策略；
- 自动扩缩、PDB、备份恢复和 GameDay。

当前 starter 只部署 Web 和 API，worker、数据层、遥测、安全策略与发布流程需要你完成。

## 目录

```text
docs/                 架构、ADR、SLO、威胁模型、Runbook
manifests/base/       Kubernetes 基础资源
manifests/overlays/   dev/prod 差异
scripts/              预检和演示脚本
evidence/             实验输出索引（不要提交大日志或凭据）
```

## 里程碑

### M1：架构与本地运行

- [ ] 更新 `docs/architecture.md`；
- [ ] API 和 Web 可部署；
- [ ] 定义服务所有权与接口；
- [ ] 创建至少一份 ADR。

### M2：交付

- [ ] CI 测试、构建、扫描并发布镜像；
- [ ] Helm 或 Kustomize 管理环境差异；
- [ ] GitOps 部署 dev；
- [ ] prod 有显式晋级与回滚流程。

### M3：可观测性与可靠性

- [ ] RED/USE Dashboard；
- [ ] 端到端 Trace；
- [ ] 结构化日志和关联 ID；
- [ ] SLO、错误预算和可执行告警；
- [ ] HPA、PDB 和容量实验。

### M4：安全与恢复

- [ ] Restricted Pod Security；
- [ ] 默认拒绝 NetworkPolicy；
- [ ] 最小权限 RBAC；
- [ ] SBOM、扫描、签名和准入验证；
- [ ] 备份恢复演练达到 RPO/RTO。

### M5：GameDay 与答辩

- [ ] 至少注入三种故障；
- [ ] 完成一次无责 Postmortem；
- [ ] 录制或现场演示 15 分钟；
- [ ] 回答架构权衡、失败模式和十倍流量演进。

## 快速开始

```bash
./projects/08-capstone/scripts/preflight.sh
kubectl apply -k projects/08-capstone/manifests/overlays/dev
./projects/08-capstone/scripts/demo.sh
```

应用镜像依赖 Lab 01 的 `cloud-native-demo:v1`，需要先 build 并 load 到当前 kind 集群。

## 最终 Definition of Done

见 [`docs/definition-of-done.md`](docs/definition-of-done.md)。只有“文档 + 自动化 + 运行证据 + 故障证据”同时存在才算完成。
