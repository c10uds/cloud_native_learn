# Lab 07：SRE、SLO 与故障演练

## 目标

- 从用户体验定义 SLI/SLO；
- 使用错误预算讨论发布速度和可靠性；
- 训练负载、容量、HPA 和 PDB；
- 使用受控故障注入开展 GameDay；
- 编写 Runbook 和无责事故复盘。

## 建议 SLO

初始练习目标：

- 可用性：30 天内成功请求比例 ≥ 99.9%；
- 时延：30 天内 95% 请求低于 300ms；
- 告警：采用多窗口、多燃烧率思路，避免仅对瞬时错误告警。

这些值不是“行业默认答案”。你需要根据用户、风险、成本和依赖重新论证。

## 部署可靠性资源

```bash
kubectl apply -f labs/07-sre-troubleshooting/k8s/pdb.yaml
kubectl apply -f labs/07-sre-troubleshooting/k8s/hpa.yaml
kubectl apply -f labs/07-sre-troubleshooting/slo/prometheus-rules.yaml
kubectl -n observability rollout restart deployment/prometheus
kubectl -n observability rollout status deployment/prometheus
```

## 负载测试

先建立端口转发：

```bash
kubectl -n demo port-forward service/demo-api 8080:80
DURATION=60 CONCURRENCY=10 ./labs/07-sre-troubleshooting/scripts/load.sh
```

这只是教学用 HTTP 负载发生器，不替代专业性能测试工具。

## GameDay

阅读并填写：

```text
labs/07-sre-troubleshooting/templates/game-day.md
```

明确授权后执行：

```bash
CONFIRM=yes ./labs/07-sre-troubleshooting/chaos/delete-random-pod.sh
```

先观察检测、告警和恢复，再考虑修复。不要在证据收集前删除集群。

## TODO(student)

- [ ] 为应用增加请求时延 histogram；
- [ ] 编写多窗口燃烧率告警；
- [ ] 测量单 Pod 饱和点；
- [ ] 制定 RPO/RTO 并执行备份恢复；
- [ ] 完成一次 Postmortem；
- [ ] 比较 retry、timeout、circuit breaker 和 load shedding。

## 验收

- [ ] SLO 有用户和业务依据；
- [ ] 告警能指向具体 Runbook；
- [ ] GameDay 有假设、停止条件和安全边界；
- [ ] 故障恢复有时间线与证据；
- [ ] 改进项有负责人、优先级和截止条件。
