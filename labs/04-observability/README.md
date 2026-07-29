# Lab 04：Metrics、Logs、Traces 与告警

## 目标

- 以 RED 方法观测 demo-api；
- 使用 Prometheus 抓取 `/metrics`；
- 编写 recording rule 和 alert rule；
- 使用 OpenTelemetry Collector 接收、处理和导出遥测数据；
- 把结构化日志中的 request ID 与一次请求关联起来。

## 准备应用

先完成 Lab 02，确保 `demo` Namespace 中存在 `demo-api` Service。

```bash
./labs/04-observability/scripts/install.sh
kubectl -n observability port-forward service/prometheus 9090:9090
```

访问 Prometheus 后查询：

```promql
demo_requests_total
rate(demo_requests_total[5m])
rate(demo_errors_total[5m]) / clamp_min(rate(demo_requests_total[5m]), 0.001)
```

生成流量：

```bash
kubectl -n demo port-forward service/demo-api 8080:80
for i in $(seq 1 100); do curl -s http://127.0.0.1:8080/ >/dev/null; done
```

## OpenTelemetry Collector

```bash
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo update
helm upgrade --install otel-collector open-telemetry/opentelemetry-collector \
  -n observability --create-namespace \
  -f labs/04-observability/otel/values.yaml
```

当前 demo-api 暴露 Prometheus metrics 和结构化日志。Trace SDK 集成留作练习；Collector 配置先训练 receiver、processor、exporter 和 pipeline 的职责。

## 故障挑战

1. 将 Prometheus target 写错，使用 Targets 页面和 Pod 日志定位；
2. 让应用产生 100% 错误，验证错误率告警表达式；
3. 制造高基数标签，解释内存和查询代价；
4. 删除 Collector exporter，观察配置校验或启动失败；
5. 设计“告警触发但无法行动”的反例并改进 annotations。

## TODO(student)

- [ ] 在 Go 应用中接入 OpenTelemetry SDK；
- [ ] 传播 W3C Trace Context；
- [ ] 增加请求时延直方图，而不是只依赖 `/work`；
- [ ] 为 Dashboard 增加流量、错误率、时延和饱和度；
- [ ] 给每条告警关联 Runbook；
- [ ] 定义日志与 metrics 的保留策略。

## 验收

- [ ] Prometheus target 为 UP；
- [ ] 能写出请求率和错误率 PromQL；
- [ ] 能解释 counter、gauge、histogram；
- [ ] 能从 request ID 找到对应日志；
- [ ] 能解释 metrics、logs、traces 各自最适合回答的问题。
