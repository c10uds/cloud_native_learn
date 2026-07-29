# Lab 02：Kubernetes 核心对象与排障

## 目标

- 将 Lab 01 镜像部署到 kind；
- 掌握 Namespace、ConfigMap、Secret、ServiceAccount、Deployment、Service；
- 观察滚动更新、探针、requests/limits、PDB 和调度；
- 体验 Job、CronJob、PVC 和 StatefulSet；
- 建立标准排障顺序。

## 部署主应用

```bash
make cluster-up
./labs/02-kubernetes-core/scripts/build-load-apply.sh
kubectl -n demo get all
kubectl -n demo port-forward service/demo-api 8080:80
```

另一个终端：

```bash
curl http://127.0.0.1:8080/
```

## 逐步观察

```bash
kubectl -n demo describe deployment demo-api
kubectl -n demo get pods -o wide --show-labels
kubectl -n demo get endpointslices
kubectl -n demo rollout status deployment/demo-api
kubectl -n demo logs deployment/demo-api --all-pods
```

## 可选对象

```bash
kubectl apply -f labs/02-kubernetes-core/extras/job.yaml
kubectl apply -f labs/02-kubernetes-core/extras/cronjob.yaml
kubectl apply -f labs/02-kubernetes-core/extras/storage.yaml
kubectl apply -f labs/02-kubernetes-core/extras/hpa.yaml
```

HPA 需要集群中存在 Metrics API；没有 metrics-server 时仍可观察 HPA 的失败条件并练习排障。

## 故障挑战

```bash
# 生成诊断快照
./labs/02-kubernetes-core/scripts/diagnose.sh

# 删除一个 Pod，观察 Deployment 恢复
./labs/02-kubernetes-core/scripts/fault-delete-pod.sh
```

手工制造并恢复：

1. 把镜像改成不存在的标签，定位 `ImagePullBackOff`；
2. 把 readiness 路径改错，比较 Pod Ready 与 Running；
3. 把 requests 调得超过节点容量，定位 Pending；
4. 把 `FAILURE_RATE` 改为 `1`，确认存活探针为何不一定失败；
5. 删除 Service selector，观察 EndpointSlice 变化；
6. 创建无法绑定的 PVC，分析 StorageClass 和事件。

## TODO(student)

- [ ] 为 Deployment 增加 topology spread constraints；
- [ ] 对比 Deployment 与 StatefulSet 的身份、存储和更新语义；
- [ ] 解释 Secret 为何不是“加密保险箱”；
- [ ] 写一份 Pending Pod 排障决策树；
- [ ] 写一次滚动升级与回滚记录。

## 验收

- [ ] 能从本地构建并 load 镜像到全部 kind 节点；
- [ ] 应用至少 2 副本，滚动升级不中断 smoke test；
- [ ] 能解释 Service selector 与 EndpointSlice；
- [ ] 能排查五种常见 Pod 状态；
- [ ] 不依赖“删集群重来”解决故障。
