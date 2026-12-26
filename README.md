# Bounty Radar

一个离线 MoonBit 库，用来追溯 GitHub 悬赏的转载来源。两个看板都标了 75 美元，点到原帖却发现作者还在申请预算。调用 `trace` 可以拿到整条引用路径，按原帖归并线索，再核实出资方的回复。

## 运行示例

安装 [MoonBit 工具链](https://www.moonbitlang.com/download) 后，在仓库根目录执行以下命令。

```sh
moon check
moon build
moon test
moon run cmd/demo
```

示例使用三个虚构帖子，预期输出如下。

```text
feed#3 -> board#2 -> sdk#1
Request: verify the sponsor's approval.
```

## 接入自己的数据

参考 [示例代码](cmd/demo/main.mbt)。调用方提供 `Map[String, Post]`，键为统一格式、区分大小写的帖子标识。每条记录包含标题 `title`、正文 `body` 和转载来源 `source`。只把明确的转载出处填为 `Some(原帖标识)`，其他帖子用 `None`。

`trace(posts, start)` 返回访问顺序 `path` 和状态 `status`。

| 状态 | 含义 | 处理建议 |
| --- | --- | --- |
| Request | 原帖命中了申请或询价关键词 | 查找出资方确认金额和指派的回复 |
| NeedsReview | 原帖没有命中这些关键词 | 人工核对预算、资格与结算条件 |
| MissingSource | 快照缺少路径末尾的帖子 | 补齐该条记录后重试 |
| Cycle | 路径末尾的帖子已访问过 | 检查相互转载的来源字段 |

前两种状态可按路径末尾的原帖标识去重。判定只使用原帖标题和正文中的少量中英文短语，可能误判。是否已获资助、是否仍可认领，需要另行核实。示例和测试均可离线运行。

## 贡献与许可

首版代码、测试和说明由 OpenAI Codex 辅助开发。采用 [MIT 许可证](LICENSE)。
