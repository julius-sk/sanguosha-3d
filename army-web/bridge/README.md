# 四对四公开回放导出

在 `army-web/` 目录运行，需要 Python 3。引擎文件只读，不做改动。

```sh
# 导出：默认种子(seed) 1，写入 bridge/sample.json
python -B ../FreeKill/FreeKill-release/packages/sgs4v4/test/luarun.py bridge/export.lua
# 另选种子和文件名（文件仍写在 bridge/ 内）
python -B ../FreeKill/FreeKill-release/packages/sgs4v4/test/luarun.py bridge/export.lua 2 seed2.json
# 测试；末尾可附加额外种子
python -B ../FreeKill/FreeKill-release/packages/sgs4v4/test/luarun.py bridge/test.lua 2 3 4
```

| 文件 | 内容 |
| --- | --- |
| replay.lua | 观察公开广播，按字段白名单(allowlist)编码 |
| export.lua | 命令行入口 |
| test.lua | 过滤、响应顺序、换将、出局、重复性和终局逐席比对 |
| sample.json | 种子 1 的真实 AI 对局 |
| synthetic.json | 人工构造通知的预期输出，不是对局 |

## 可重复性

原测试框架只固定房间种子，同一种子每次结果仍不同。AI 会调用未设种子的 `math.random`，Lua 的 `pairs` 遍历顺序也随进程变化。replay.lua 仅在自己的 Lua 虚拟机(VM)内固定这两项。因此种子 1 的对局与原框架直接运行的结果不同，规则不变。更换引擎、扩展包或 Lua 版本后需重新导出。

## 字段约定

- `card` 是引擎内部牌名，如 `fire__slash`，也包括装备牌。
- `response` 包含打出的牌，以及抵消另一张牌的闪和无懈可击。现有格式不记录它响应哪张牌。
- `targets` 取使用时公告的顺序，公告未列目标时为空数组。
- 体力数值未变的重复广播不输出。换将途中的体力重置并入 `replacement`。

## 需 Codex 确认的缺口

引擎路径以 `FreeKill-release/` 为根。

1. **群体牌的公告顺序不等于结算顺序。** 公告在 `ltk/server/events/usecard.lua:229`，之后 `onAim` 才按行动顺序排序(`sortByAction`)。例如 sample.json 第 19 条由 4 号位使用，目标从 1 号位列起，结算从 5 号位开始。动画应跟随后续 `response` 和 `health` 的顺序。
2. **目标在公告后改变时没有记录。** `onAim` 中的技能可转移、增加或取消目标，`targets` 保留原公告。
3. **借刀杀人的第二目标没有字段。** 它由 `#CardUseCollaborator` 单独公告(`usecard.lua:103`)。
4. **终局主帅只记为 `dead`。** 胜负判定(`ltk/server/events/death.lua:134`)先结束对局，出局日志(`packages/sgs4v4/core.lua:186`)不会发出，因此不推断 `eliminated`。
5. **召唤单位不在八席内。** 它作为来源或席位的事件会被略去，作为目标时从 `targets` 移除。

## 覆盖情况

| 情形 | 真实 AI 对局 | 引擎脚本房间 | 合成通知 |
| --- | --- | --- | --- |
| 用牌、响应、体力、阵亡、等待、接替、出局、终局 | 种子 1 | 有 | 有 |
| 南蛮入侵 | 种子 1 | 有，含响应顺序 | 无 |
| 万箭齐发 | 种子 2、4、5、6、7、9 | 有，含响应顺序 | 无 |
| 负体力 | 种子 2、7 | 无 | 有 |
| 换将以外的复活 `active` | 无 | 无 | 有 |
| 隐藏字段、定向私有消息、召唤单位编号过滤 | 无 | 无 | 有 |

未覆盖：真人联机、投降、平局、真实召唤单位、基础包以外的武将，以及暗置声明类技能。
