# 威胁模型

## 资产

- 用户与订单数据；
- 集群、Registry 和 Git 凭据；
- 构建产物与签名密钥；
- 遥测数据。

## 信任边界

TODO(student)：在架构图中标出互联网、集群入口、Namespace、数据库和 CI 边界。

## 威胁与缓解

| 威胁 | 攻击路径 | 影响 | 预防 | 检测 |
|---|---|---|---|---|
| 镜像被替换 | TODO | TODO | 签名/摘要 | 准入审计 |
| ServiceAccount 滥用 | TODO | TODO | 最小权限 | API 审计 |
| 横向移动 | TODO | TODO | NetworkPolicy | 网络遥测 |
| Secret 泄漏 | TODO | TODO | 外部 Secret/轮换 | 泄漏扫描 |
