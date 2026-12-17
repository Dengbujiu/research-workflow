# research-workflow

用一篇锚点论文启动研究，在本地读文献、讨论想法，可选用 SSH 在远程服务器做实验。研究方向和限制由每个项目单独确定。

## 安装与使用

首次安装可在 Bash 或 Windows Git Bash 运行以下命令。已有同名技能时先核对本地修改。

```bash
git clone -b feature/remote-research https://github.com/Dengbujiu/research-workflow.git ~/.codex/skills/research-workflow
```

Claude Code 用户将目标目录换成 `~/.claude/skills/research-workflow`。在 Codex 中可以直接说

> $research-workflow 在当前项目初始化科研工作流。先和我讨论研究主线、锚点论文、硬性限制和偏好，未确定的先留着。

已有项目直接说「读交接，接着上次做」。手动建目录可用下面的命令，重复运行只补缺。已存在的 AGENTS.md、交接、评测记录和 .gitignore 会保留，旧项目需核对已有约定及忽略规则。

```bash
rw="$HOME/.codex/skills/research-workflow/scripts"
bash "$rw/init-project.sh" .
# 下载锚点或相关文献，替换为实际 arXiv 编号
bash "$rw/fetch-paper.sh" 2301.11305 --anchor
bash "$rw/fetch-paper.sh" 1706.03762 attention
```

## 五个阶段

| 阶段 | 工作与记录 |
|---|---|
| 锚点精读 | 在 anchor/notes.md 中区分原文、推断和实测，标明出处 |
| 调研与复现 | 通过 related_work/matrix.md 对比各领域工作，复现报告放在 复现/ |
| 头脑风暴 | brainstorm.md 记讨论和决定，ideas/index.md 分开管理主线和独立储备，成熟想法再建卡片 |
| 实验验证 | dataset.md 记数据，experiment/evaluation.md 定口径，experiment/results.md 追加全部结果 |
| 论文撰写 | 在 paper/ 中整理文稿和图表，逐项核对贡献与证据 |

阶段可以并行或回退。新会话先读 AGENTS.md 和 handoff.md，有进展就更新交接。

默认共同探索（C）。可以说「切到 A，先听我提想法」或「切到 B，主动提几个备选」。优先改进锚点（P0），再看主线内的其他问题（P1）。偏离方向的灵感保留在储备区。默认单 Agent，必要时可说「请另一个 Agent 独立审阅这个方案」。

## 按需生成记录

在已初始化的项目根目录运行 `bash "$rw/new-record.sh" 参数`。只在需要记录实际内容时创建，随后结合已有材料填写。已有记录先读再补，保留原文与引用。按任务裁剪不适用的栏目，缺失证据标为待核实。手动管理的项目可直接参考相应模板。

| 记录 | 参数示例 | 项目路径 |
|---|---|---|
| [锚点精读](assets/templates/anchor-notes.md) | `anchor` | anchor/notes.md |
| [普通论文笔记](assets/templates/notes.md) | `notes P001` | related_work/P001/notes.md |
| [文献矩阵](assets/templates/matrix.md) | `matrix` | related_work/matrix.md |
| [基线复现](assets/templates/reproduction.md) | `reproduction baseline` | 复现/baseline.md |
| [成熟想法](assets/templates/idea.md) | `idea I001` | ideas/I001.md |
| [实验方案、执行和分析](assets/templates/experiment.md) | `experiment E001` | experiment/E001.md |
| [论文叙事和大纲](assets/templates/paper.md) | `paper` | paper/outline.md |

编号和名称按项目替换，论文目录名沿用下载时的名称。每次实验简要追加到 results.md，需要详细设计或分析时才生成实验文档。同一实验后续进展写回原文档。

## 远程实验

按[远程指南](references/remote.md)配置项目独立的 SSH 别名与路径，检查 GPU、同步指定的已提交代码、用 tmux 运行，按需查询和回传。没有常驻监控。示例请求如下。

> $research-workflow 使用 SSH 别名 lab-gpu 和目录 /srv/projects/vision 检查环境，先不训练。

> $research-workflow 同步 train.sh、src 和 configs，启动 vision-base-s42。记录版本和任务状态。

> $research-workflow 查询 vision-base-s42，结束后取回指标，更新实验记录和交接。

## 离线测试

在仓库根目录运行 `bash tests/project.sh` 和 `bash tests/remote.sh`。测试使用临时项目及模拟下载、SSH 和 tmux，不连接真实服务器。

## License

Apache License 2.0
