# 阶段 3：打包与持续交付

建议时间：4 周。实验入口：[`labs/03-packaging-delivery`](../../labs/03-packaging-delivery/README.md)。

## 学习顺序

1. Helm Chart、template、values、helpers 和 release state；
2. Kustomize base、overlay、patch 和 transformer；
3. CI 的 test、lint、build、scan、publish；
4. 滚动、蓝绿、金丝雀与回滚；
5. 数据库迁移和向后兼容发布。

## 必须提交的证据

- [ ] Chart lint/render/install/test；
- [ ] dev/prod overlay 差异说明；
- [ ] CI 成功记录；
- [ ] 一次失败升级和回滚；
- [ ] 发布策略 ADR。
