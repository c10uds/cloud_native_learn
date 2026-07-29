# 阶段 2：Kubernetes 核心

建议时间：6 周。实验入口：[`labs/02-kubernetes-core`](../../labs/02-kubernetes-core/README.md)。

## 学习顺序

1. API Server、etcd、scheduler、controller-manager、kubelet；
2. Pod 生命周期、探针、资源和终止流程；
3. Deployment、ReplicaSet、Job、CronJob；
4. Service、EndpointSlice、DNS 与数据路径；
5. ConfigMap、Secret、ServiceAccount、RBAC；
6. PV/PVC、StatefulSet、HPA、PDB 和调度。

## 必须提交的证据

- [ ] 应用在 kind 的部署与升级记录；
- [ ] 五类常见 Pod 故障诊断；
- [ ] Service/EndpointSlice 数据流图；
- [ ] PVC 与 StatefulSet 实验；
- [ ] 不重建集群完成的一次复杂排障。
