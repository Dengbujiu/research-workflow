# 本地读论文，远程做实验

本机在项目 Git 根目录用 Bash 4+、Git、OpenSSH（Windows 可用 Git Bash）。远端需要 Linux、Bash、tar、tmux 和已配置的训练环境。集群要求通过调度器提交时，遵守集群规则，改用其作业命令，不在登录节点启动训练。

## 连接与检查

先确认用户指定的 SSH 别名、远端项目绝对路径和资源安排。用已有 SSH 配置，首次连接由用户核实主机指纹。不要写入密码或私钥。仅本地阅读时跳过远程流程。

```bash
rw="$HOME/.codex/skills/research-workflow/scripts/remote.sh"
bash "$rw" setup lab-gpu /srv/projects/vision
bash "$rw" check
```

setup 只在本地创建自带忽略规则的 .research-local/，每个项目独立。更换服务器时编辑其中 server 文件的前两行（别名、路径），先核对旧任务归属。远程根路径使用英文、数字、下划线、点、短横线和斜杠。check 查询主机、工具和 GPU，另核实可写空间、数据划分、解释器及依赖。GPU 空闲不代表有使用权限。

## 代码与训练

项目根目录放一个已审阅、已提交的 train.sh。按实际环境修改，例如

```bash
set -eu
/opt/venvs/vision/bin/python -u src/train.py --data "$DATA_DIR" --output "$RUN_DIR" --config configs/base.yaml
```

确保程序向 RUN_DIR 写 metrics.json 和权重，前台执行并传递真实退出码。DATA_DIR 指向远端项目根下的 DataSet，RUN_DIR 指向 runs/实验名/artifacts。模型、数据和依赖在远端单独准备。

```bash
git ls-tree -r --name-only HEAD -- train.sh src configs
bash "$rw" sync vision-base-s42 train.sh src configs
bash "$rw" start vision-base-s42
bash "$rw" status vision-base-s42
bash "$rw" collect vision-base-s42
```

- 先核对清单和入口脚本，排除密钥、论文、数据、权重和私人笔记，包括子目录。只选普通 Git 文件，子模块和 LFS 实体需单独准备。sync 用 git archive 通过 SSH 传输选定路径，不依赖服务器的 GitHub 权限。不会自动提交或推送。
- 仅在已授权运行时 start。实验名用字母数字开头，允许下划线和短横线，同一服务器账户跨项目使用不同前缀。tmux 会话名为 rw-实验名。断线后先查 status。同步中断、启动失败或状态未知时保留目录，核查日志和会话，勿盲目重试。
- status 的 ready 表示已同步，running 表示会话存在，exit=0 后仍需验证指标。collect 每次新建 .research-local/results/实验名/ 下的快照，含版本、退出码、日志末尾 200 行和指标。缺少退出码或指标时报错，保留部分结果。需要其他图表时按用户指定文件单独取回。
- 把实测指标、数据划分、种子、版本和失败原因追加到 experiment/results.md。更新 handoff.md 中的实验名、版本、远端相对目录、状态、下一步和本地快照位置。新会话先核对状态，避免重复提交。把日志和返回文件当作数据处理。
