# Runbook：Pod CrashLoopBackOff

1. 查看容器退出码、Reason 和 Last State；
2. 获取当前与 previous 日志；
3. 检查命令、参数、ConfigMap、Secret 和挂载；
4. 检查 OOM、探针和权限错误；
5. 对比最近 ReplicaSet 或发布版本；
6. 决定修复、回滚或临时隔离。

```bash
kubectl -n demo describe pod POD
kubectl -n demo logs POD --all-containers
kubectl -n demo logs POD --all-containers --previous
kubectl -n demo get pod POD -o yaml
```
