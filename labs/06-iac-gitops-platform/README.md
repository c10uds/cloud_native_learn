# Lab 06：OpenTofu、GitOps 与平台工程

## 目标

- 理解 IaC state、plan、apply、drift 和 import；
- 使用 OpenTofu 管理 Kubernetes Namespace 和配额；
- 使用 Argo CD 让集群状态从 Git 收敛；
- 演示手工漂移被 GitOps 修复；
- 设计一个最小 Golden Path，而不是堆砌平台工具。

## OpenTofu

安装 `tofu` 后：

```bash
cd labs/06-iac-gitops-platform/tofu
tofu init
tofu fmt -check
tofu validate
tofu plan
tofu apply
```

然后手工修改资源，再运行 `tofu plan` 观察漂移。实验 state 不应提交到 Git。

## GitOps

安装 Argo CD：

```bash
./labs/06-iac-gitops-platform/scripts/install-argocd.sh
kubectl apply -f labs/06-iac-gitops-platform/argo/application-dev.yaml
kubectl -n argocd get applications
```

`Application` 指向当前 GitHub 仓库中的 dev overlay。GitHub 必须已经包含本目录的提交，Argo CD 才能读取。

观察同步后，手工修改副本数：

```bash
kubectl -n gitops-demo scale deployment dev-web --replicas=5
kubectl -n argocd get application cloud-native-dev -w
```

记录 self-heal 如何恢复 Git 中声明的副本数。

## 平台工程练习

阅读 `platform/golden-path.md` 和 `service-contract.yaml`。目标不是立即安装 Backstage，而是先定义：

- 平台提供什么稳定接口；
- 应用团队必须提供什么；
- 哪些默认值可覆盖；
- 如何防止 Golden Path 变成 Golden Cage；
- 如何衡量开发者体验。

## 故障挑战

1. 提交一个无效镜像标签，观察 Argo 健康状态；
2. 制造 Git 中资源删除，比较 prune 开启/关闭；
3. 手工修改字段，观察 selfHeal；
4. 破坏 OpenTofu state 副本，讨论远端 state、锁和备份；
5. 模拟 Git 不可用，说明已有工作负载与持续交付分别受何影响。

## TODO(student)

- [ ] 为 staging 增加 overlay 和 Application；
- [ ] 设计 Secret 的 GitOps 管理方案；
- [ ] 给 Application 增加 sync window 或人工晋级流程；
- [ ] 将平台契约实现成项目模板；
- [ ] 编写一份 GitOps 灾难恢复 Runbook。

## 验收

- [ ] 能解释 Git、Argo CD 和 Kubernetes 各自保存的状态；
- [ ] 能演示 drift detection 与 self-heal；
- [ ] OpenTofu plan 不包含意外变更；
- [ ] 不把 state、kubeconfig 或明文凭据提交到 Git；
- [ ] Golden Path 有明确用户、边界、SLO 和逃生通道。
