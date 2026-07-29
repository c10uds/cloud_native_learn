# 架构设计

## 上下文

TODO(student)：用户是谁、核心业务流程是什么、数据敏感度和业务约束是什么？

```mermaid
flowchart LR
  User[User] --> Web[Web]
  Web --> API[Order API]
  API --> DB[(Database)]
  API --> Queue[(Queue)]
  Queue --> Worker[Worker]
  API --> OTel[OTel Collector]
  Web --> OTel
  Worker --> OTel
  OTel --> Obs[Metrics / Logs / Traces]
  Git[Git] --> GitOps[GitOps Controller]
  GitOps --> K8s[Kubernetes]
```

## 关键流程

TODO(student)：补充下单、查询、异步处理的时序图。

## 非功能需求

- 可用性：见 `slo.md`；
- 安全：见 `threat-model.md`；
- 恢复：TODO RPO/RTO；
- 容量：TODO 基线和十倍流量方案；
- 成本：TODO 资源与保留周期估算。

## 失败模式

| 组件 | 失败方式 | 用户影响 | 检测 | 缓解 |
|---|---|---|---|---|
| Web | TODO | TODO | TODO | TODO |
| API | TODO | TODO | TODO | TODO |
| DB | TODO | TODO | TODO | TODO |
| Queue | TODO | TODO | TODO | TODO |
