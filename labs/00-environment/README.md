# Lab 00：Linux 与本地 Kubernetes 环境

## 目标

- 建立 Linux 环境基线；
- 理解 Docker daemon、CLI 和 Unix socket 的关系；
- 创建 1 control-plane + 2 worker 的 kind 集群；
- 收集节点、系统 Pod 和网络信息；
- 第一次观察 Kubernetes 控制循环。

## 步骤

```bash
cd /path/to/cloud_native_learn
make doctor | tee notes/environment-baseline.txt
make cluster-up
make verify
./labs/00-environment/verify.sh
```

## 控制循环实验

```bash
kubectl -n kube-system get pods -l k8s-app=kube-dns \
  -o custom-columns=NAME:.metadata.name,UID:.metadata.uid,OWNER:.metadata.ownerReferences[0].kind

pod=$(kubectl -n kube-system get pods -l k8s-app=kube-dns \
  -o jsonpath='{.items[0].metadata.name}')
kubectl -n kube-system delete pod "$pod"
kubectl -n kube-system get pods -l k8s-app=kube-dns -w
```

记录新旧 Pod 的名字、UID 和 owner，并回答：到底是谁把它创建回来的？

## 故障挑战

1. 停止 Docker，再运行 `kind get clusters`；
2. 恢复 Docker，说明客户端错误与 daemon 错误有何不同；
3. 导出集群日志，而不是立即删集群：

```bash
kind export logs notes/kind-logs
```

## 验收

- [ ] `make doctor` 无必需项错误；
- [ ] 3 个节点均为 Ready；
- [ ] 能解释 kind 节点为什么表现为 Docker 容器；
- [ ] 有一篇 CoreDNS 删除与重建记录；
- [ ] 能说清 `kubectl → API Server → controller → kubelet` 的控制流。
