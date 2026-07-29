# Linux 实验环境

## 支持范围

课程内容以 Linux 为主：

- 自动化安装：Debian、Ubuntu；
- 可手动使用：Fedora、RHEL、Rocky Linux、AlmaLinux、Arch Linux 等；
- Shell：Bash；
- 容器运行时：Docker Engine；
- 本地 Kubernetes：kind。

Kubernetes YAML、Helm Chart、应用代码和学习笔记与具体 Linux 发行版基本无关。软件安装、服务管理、网络工具包名称可能因发行版而不同。

## 建议资源

用于三节点 kind 实验的建议下限：

- 4 个 CPU 核心；
- 8 GiB 内存；
- 40 GiB 可用磁盘；
- 支持虚拟化的原生 Linux 或 Linux 虚拟机。

资源不足时，可以把 `labs/00-environment/kind-config.yaml` 改为一个 control-plane 和一个 worker。

## Debian/Ubuntu 快速开始

```bash
# 只查看计划，不做修改
make bootstrap

# 阅读脚本
less scripts/bootstrap-linux.sh

# 明确执行安装
./scripts/bootstrap-linux.sh --install
```

脚本安装：

- Git、Make、curl、jq、Python 和常用 Linux/网络诊断工具；
- Docker Engine；
- kubectl；
- kind；
- Helm。

脚本会把登录用户加入 `docker` 组。该组能够控制 Docker daemon，实际上拥有主机的 root 等价权限。只应在个人学习主机或你信任用户的环境中这样配置。

安装后注销并重新登录，然后执行：

```bash
make doctor | tee notes/environment-baseline.txt
make cluster-up
make verify
```

## 其他发行版

自动安装脚本不会修改非 Debian/Ubuntu 系统。请根据发行版安装以下命令，并确保当前用户可以执行 `docker info`：

```text
git make curl jq python3
docker kubectl kind helm
```

可选工具：

```text
yq go tofu terraform
```

工具安装完成后，仓库中的 `make doctor`、`make cluster-up` 和后续实验保持一致。

## Git 跨设备同步

建议每个实验使用独立提交：

```bash
git status
git add README.md ROADMAP.md PROGRESS.md curriculum docs labs notes scripts Makefile
git commit -m "chore: initialize Linux cloud-native lab"
git push
```

另一台 Linux 设备同步：

```bash
git pull --rebase
make doctor
```

不要提交：

- `~/.kube/config`；
- SSH 私钥；
- 云厂商访问密钥；
- Registry token；
- 包含真实凭据的 `.env` 或 Kubernetes Secret；
- Terraform/OpenTofu state。

## 常见问题

### Docker 已安装，但 `docker info` 权限不足

```bash
sudo usermod -aG docker "$USER"
```

然后注销并重新登录。不要把 Docker socket 设置成全员可写。

### Docker 服务没有启动

```bash
sudo systemctl enable --now docker
systemctl status docker --no-pager
```

### kind 创建集群失败

依次收集证据：

```bash
docker info
docker ps -a
kind get clusters
kind export logs ./notes/kind-logs
```

不要在保存日志前立即删除集群。
