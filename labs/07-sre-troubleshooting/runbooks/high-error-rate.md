# Runbook：Demo API 高错误率

## 告警含义

成功请求比例正在快速消耗 99.9% 可用性目标的错误预算。

## 第一响应

1. 确认告警时间窗口、影响范围和是否为真实用户流量；
2. 检查最近发布与配置变更；
3. 对比请求率，排除“极低流量导致比例失真”；
4. 查看 Pod Ready、重启、事件和资源使用；
5. 使用 request ID 关联错误日志。

## 命令

```bash
kubectl -n demo get deploy,pods,service,endpointslices
kubectl -n demo get events --sort-by=.lastTimestamp | tail -n 30
kubectl -n demo logs deployment/demo-api --all-pods --since=15m
kubectl -n demo rollout history deployment/demo-api
```

## 缓解选项

- 回滚最近发布；
- 临时关闭错误配置或故障功能；
- 扩容仅适用于容量导致的错误；
- 限流或降级非核心流量。

## 禁止动作

- 未保存证据就删除集群；
- 不验证根因就盲目扩容；
- 为消除告警而调高阈值。
