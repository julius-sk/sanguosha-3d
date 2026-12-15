# Claude Code 首轮任务

实现独立的四对四公开回放(replay)导出工具。代码、测试和脱敏样本放在 army-web/bridge/。从上级目录的 FreeKill/FreeKill-release/ 读取现有逻辑。保留原规则、测试框架和三维场景。具体入口见 README.md。

## 与 Codex 约定的首版数据格式

输出 UTF-8 JSON，对局根对象包含 version、seats、events。version 为 1。seats 按开局座次排列，八个对象各含 seat、hp、maxHp。seat 为 1 到 8 的固定席位号，换将沿用原席位。events 按发生顺序排列，每项含从 1 连续递增的 seq 和 type。首轮按下表选择公开字段。

| type | 额外字段 | 含义 |
| --- | --- | --- |
| card | source、card、targets | 来源席位、已公开牌名、按公开顺序排列的目标席位数组 |
| response | seat、card | 已公开打出的响应牌。未观察到响应时不推断失败 |
| health | seat、hp、maxHp | 服务器更新后的绝对值，保留零或负数 |
| status | seat、state | active、dead、waiting、eliminated 分别表示在场、阵亡、等待接替、已出局。仅记录已确认变化 |
| replacement | seat、hp、maxHp | 同一席位接替者正式登场，恢复在场状态 |
| end | 无 | 对局结束 |

只写表中字段。不要复制原始消息、玩家账号、未公开身份、备用将或暗牌。若现有通知无法区分某些状态，列明缺口和相关代码位置，交 Codex 确认。

## 交付检查

给出运行目录、命令、固定随机种子和一份可重放样本。验证重复运行顺序一致，逐席比对终局体力，检查每类事件的字段白名单(allowlist)。用人工构造的隐藏字段验证过滤效果。注明真实对局未覆盖的情形，合成测试数据单独存放。
