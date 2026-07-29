# 实验索引

所有实验均已预先创建，便于通过 Git 迁移到其他 Linux 机器。建议按顺序完成，因为后续阶段会复用前一阶段产物。

| 阶段 | 实验 | 主要产物 | 前置条件 |
|---|---|---|---|
| 00 | [环境与 Linux 基础](00-environment/README.md) | kind 集群、环境基线 | Linux |
| 01 | [容器工程](01-containers/README.md) | Go API、镜像、Compose | 00 |
| 02 | [Kubernetes 核心](02-kubernetes-core/README.md) | Deployment、Service、存储、工作负载 | 01 |
| 03 | [打包与交付](03-packaging-delivery/README.md) | Helm、Kustomize、CI | 02 |
| 04 | [可观测性](04-observability/README.md) | Prometheus、告警、Collector | 03 |
| 05 | [网络与安全](05-networking-security/README.md) | NetworkPolicy、RBAC、Pod Security | 04 |
| 06 | [IaC、GitOps 与平台](06-iac-gitops-platform/README.md) | OpenTofu、Argo CD、Golden Path | 05 |
| 07 | [SRE 与故障处理](07-sre-troubleshooting/README.md) | SLO、GameDay、Runbook | 06 |
| 08 | [综合项目](../projects/08-capstone/README.md) | 生产风格交付与答辩 | 00–07 |

## 统一规则

每个阶段都要留下四类证据：

1. **Explain**：原理说明或架构图；
2. **Build**：可重复执行的命令和配置；
3. **Break/Fix**：故障现象、假设、证据和根因；
4. **Operate**：监控、安全、容量、升级与回滚考虑。

带有 `TODO(student)` 的位置是练习，不要在开始阶段前提前填答案。
