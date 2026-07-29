# Lab 05：Kubernetes 网络与安全

## 目标

- 应用 Pod Security Restricted 风格配置；
- 使用默认拒绝 NetworkPolicy；
- 只允许指定客户端访问 API，并允许必要 DNS；
- 使用最小权限 ServiceAccount、Role 和 RoleBinding；
- 使用 `kubectl auth can-i` 验证授权，而不是凭感觉判断。

## 准备

kind 默认网络插件不用于本实验的 NetworkPolicy 验证，因此创建一个独立集群并安装 Cilium：

```bash
./labs/05-networking-security/scripts/setup-cluster.sh
kubectl -n secure-demo get all
```

返回主实验集群：

```bash
kubectl config use-context kind-cloud-native-lab
```

## 网络验证

允许的客户端：

```bash
kubectl -n secure-demo exec deploy/allowed-client -- \
  curl -fsS http://demo-api/healthz
```

没有授权标签的客户端，预期访问超时：

```bash
kubectl -n secure-demo exec deploy/denied-client -- \
  curl --connect-timeout 3 http://demo-api/healthz
```

## RBAC 验证

```bash
./labs/05-networking-security/scripts/audit.sh
```

## 故障挑战

1. 删除 DNS egress 规则，区分 DNS 失败和 TCP 失败；
2. 把 Service selector 改错，观察策略允许但 Endpoint 不存在；
3. 给 Role 增加通配符，解释权限扩大范围；
4. 尝试部署 root/privileged Pod，记录 Pod Security 的结果；
5. 检查应用是否真的需要 ServiceAccount token。

## TODO(student)

- [ ] 绘制 Pod → CoreDNS → Service → Endpoint 的数据流；
- [ ] 为 Prometheus 增加跨 Namespace 的最小入口策略；
- [ ] 为 egress 到外部 API 设计策略；
- [ ] 对镜像执行 SBOM、扫描和签名；
- [ ] 写一份最小权限评审清单。

## 验收

- [ ] 默认 ingress/egress 均拒绝；
- [ ] 允许客户端能访问，未授权客户端不能访问；
- [ ] DNS 在显式规则下工作；
- [ ] auditor 只能读取 Pod，不能删除 Pod 或读取 Secret；
- [ ] 所有工作负载符合非 root、无提权、drop capabilities、seccomp 要求。
