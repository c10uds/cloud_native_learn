# Runbook：服务不可用

## 影响确认

- 哪条用户旅程失败？
- 影响多少请求、用户和区域？
- 是完全失败还是性能退化？

## 证据

```bash
kubectl -n capstone get deploy,pods,service,endpointslices
kubectl -n capstone get events --sort-by=.lastTimestamp | tail -n 50
kubectl -n capstone logs deployment/order-api --all-pods --since=15m
```

## 决策树

TODO(student)：分别处理无 Endpoint、Pod 不 Ready、错误率升高、依赖失败和容量不足。

## 缓解与回滚

TODO(student)
