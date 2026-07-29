# 云原生高手路线图

## 使用方式

每阶段都有四类验收：

- **Explain**：不看资料讲清机制；
- **Build**：从零搭建；
- **Break/Fix**：制造并定位故障；
- **Operate**：考虑监控、安全、升级、成本和日常维护。

只有四项都通过，才视为掌握。会执行 `kubectl apply` 不等于掌握 Kubernetes。

---

## 阶段 0：计算机与运维基础（2 周）

### 学习主题

- Linux 文件、权限、进程、信号、内存、文件描述符和 system call 基础；
- TCP/IP、路由、DNS、HTTP/TLS、端口、NAT 和负载均衡；
- Shell、Git、JSON/YAML、Makefile 和基础 Python/Go；
- “声明式状态”和“控制循环”思维。

### 必做实验

- 用 `ps/lsof/netstat(or ss)/curl/dig` 建立一次 HTTP 请求的证据链；
- 捕获并解释 DNS 查询、TCP 建连和 HTTP 请求；
- 编写一个幂等 Shell 脚本并为失败路径添加检查；
- 画出“浏览器访问一个域名”全过程。

### 晋级门槛

能解释进程与容器的区别、端口与 socket 的区别，以及 DNS、路由或证书故障各自应从哪里取证。

## 阶段 1：容器原理与工程化（3 周）

### 学习主题

- namespaces、cgroups、capabilities、seccomp、联合文件系统；
- OCI image/runtime 规范，containerd、低层运行时与 CLI 的职责边界；
- Dockerfile、构建缓存、多阶段构建、镜像分层与 SBOM；
- PID 1、信号转发、只读文件系统、非 root 用户和资源限制。

### 必做项目

将一个小型 HTTP 服务容器化：镜像尽可能小、非 root 运行、带健康检查、支持优雅退出，并提供构建与漏洞扫描命令。

### 故障挑战

- 容器启动即退出；
- 架构不匹配；
- DNS 不通；
- 磁盘层膨胀；
- 应用收不到终止信号；
- OOMKilled。

## 阶段 2：Kubernetes 核心（6 周）

### 学习主题

- API Server、etcd、scheduler、controller-manager、kubelet 的职责；
- desired state、reconciliation、level-triggered controller；
- Pod 生命周期、探针、requests/limits、QoS、优雅终止；
- Deployment、StatefulSet、DaemonSet、Job/CronJob；
- Service、EndpointSlice、DNS、Ingress/Gateway 基础；
- ConfigMap、Secret、ServiceAccount、RBAC；
- PV/PVC/StorageClass；
- 调度、污点/容忍、亲和性、PDB、HPA。

### 必做项目

在本地集群部署前端、API、数据库与异步任务组成的应用，加入：

- 配置与 Secret；
- requests/limits 和探针；
- 持久化；
- 水平扩缩容；
- PDB 与滚动升级；
- NetworkPolicy；
- 一键部署和清理。

### 晋级门槛

面对 Pending、CrashLoopBackOff、ImagePullBackOff、OOMKilled、探针失败、Service 不通、PVC Pending，能按证据链定位而非盲目重启。

## 阶段 3：应用打包与持续交付（4 周）

- Helm 模板、values 设计、依赖、hooks 与测试；
- Kustomize overlays 与环境差异；
- CI 中的 lint、test、build、scan、sign、publish；
- 滚动、蓝绿、金丝雀发布及数据库迁移策略；
- 版本、回滚和变更审计。

**产物**：通用 Helm Chart、开发/预发/生产配置、CI 流水线及一次失败发布复盘。

## 阶段 4：可观测性（4 周）

- Metrics、Logs、Traces、Profiles 的适用边界；
- Prometheus 数据模型、PromQL、采集和告警；
- 结构化日志、关联 ID、日志基数和保留策略；
- OpenTelemetry SDK、Collector、context propagation；
- RED、USE、Golden Signals；
- Dashboard 与告警的可操作性。

**产物**：从用户错误追踪到具体服务、实例和代码路径的完整排障演示。

## 阶段 5：网络、安全与供应链（5 周）

- Pod 网络、Service 转发、CNI、CoreDNS、NetworkPolicy；
- Ingress 与 Gateway API、TLS、服务间通信；
- 最小权限 RBAC、Pod Security、SecurityContext；
- Secret 管理、证书轮换、策略即代码；
- 镜像扫描、SBOM、签名、来源证明与准入控制；
- Kubernetes 威胁模型和多租户边界。

**产物**：默认拒绝网络策略、最小权限身份、安全基线、供应链验证和攻击路径说明。

## 阶段 6：IaC、GitOps 与平台工程（5 周）

- IaC 状态、模块、plan/apply、漂移和远端状态；
- GitOps reconciliation、同步、回滚、Secret 处理；
- Argo CD 或 Flux；
- Crossplane/Operators 的适用边界；
- Backstage 或轻量开发者门户；
- Golden Path、平台 API、认知负担和自服务。

**产物**：用 Git 提交驱动多环境部署，演示漂移修复、回滚和审计。

## 阶段 7：SRE、性能与故障处理（4 周）

- SLI/SLO、错误预算和告警策略；
- 容量规划、负载测试、瓶颈分析；
- 高可用、备份恢复、RPO/RTO、灾难演练；
- 排队、限流、熔断、重试和退避；
- Incident Command、时间线、无责复盘；
- 成本可见性和资源效率。

**产物**：一次 GameDay，包括故障注入、检测、响应、恢复、事故报告和改进项。

## 阶段 8：综合项目（6 周）

建设一个生产风格平台，至少包含：

- 3 个以上服务和一个有状态组件；
- 自动化测试、镜像构建、扫描和签名；
- Helm/Kustomize + GitOps 多环境交付；
- Metrics、Logs、Traces 和 SLO；
- RBAC、NetworkPolicy、Secret 与策略；
- 自动扩缩、PDB、备份恢复和故障演练；
- ADR、架构图、Runbook、Postmortem 和成本说明。

### 最终答辩

你必须能解释每个组件为何存在、替代方案是什么、失败模式是什么，以及如果流量增长十倍如何演进。

---

## 可选认证节点

认证用于检查知识盲区，不应代替项目经验：

1. 入门后：KCNA；
2. Kubernetes 核心后：CKA 或 CKAD；
3. 安全阶段后：CKS；
4. 运维方向可补充云厂商或 Linux/网络认证。

考试规则会变化，报名时以认证机构官方网站为准。
