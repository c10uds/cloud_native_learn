# Lab 03：Helm、Kustomize 与持续交付

## 目标

- 将 Kubernetes 配置打包为可复用 Helm Chart；
- 使用 Kustomize 管理环境差异；
- 理解 lint、render、diff、upgrade、rollback；
- 在 CI 中验证 Go、容器和 Kubernetes 交付物。

## Helm

```bash
helm lint labs/03-packaging-delivery/helm/demo-api
helm template demo-api labs/03-packaging-delivery/helm/demo-api \
  --namespace demo --values labs/03-packaging-delivery/helm/demo-api/values.yaml

helm upgrade --install demo-api labs/03-packaging-delivery/helm/demo-api \
  --namespace demo --create-namespace --wait

helm history demo-api -n demo
helm rollback demo-api 1 -n demo
```

## Kustomize

```bash
kubectl kustomize labs/03-packaging-delivery/kustomize/overlays/dev
kubectl apply -k labs/03-packaging-delivery/kustomize/overlays/dev
```

生产 overlay 默认只是渲染练习，不应在本地误称为真实生产环境。

## 发布故障挑战

1. 把 readiness 路径改错后执行 Helm upgrade；
2. 使用 `--atomic --timeout 2m` 观察失败行为；
3. 比较 Helm release state 与 Git 中清单；
4. 制造不可兼容 values，给 `values.schema.json` 增加约束；
5. 设计数据库迁移先于应用、兼容应用和清理迁移三个阶段。

## TODO(student)

- [ ] 增加 `values.schema.json`；
- [ ] 为 Chart 添加 NetworkPolicy 开关；
- [ ] 设计 dev/staging/prod values 合并策略；
- [ ] 在 CI 中加入镜像扫描和签名；
- [ ] 写一次失败发布和回滚复盘。

## 验收

- [ ] Chart lint 通过；
- [ ] Helm 和 Kustomize 渲染结果都能解释；
- [ ] 能进行升级、历史查看和回滚；
- [ ] CI 不依赖个人 kubeconfig 或真实 Secret；
- [ ] 能说明 Helm 与 GitOps 的状态所有权差异。
