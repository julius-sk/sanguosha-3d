# 苍野 · 八阵川｜给另一台 Windows 电脑上 Codex 的交接提示词

请接手我的三维（3D）三国四对四卡牌项目。读完这份文件后，先查看当前项目的代码、文档和实际画面，恢复工作上下文（context）。下面是上一台电脑的交接记录，基准为 dcf91a7。如果已有更新，以最新代码和实测为准。不要假装能读取另一台电脑的私有对话。若我只要求恢复进度，先简短报告你核实了什么、下一步准备做什么，等我给出开发指令。

## 1　我想做的游戏

项目名为《苍野 · 八阵川》。保留八人环形牌局的身份推理、出牌、距离、响应和后备机制。每个席位在战场上是一整支军队，玩家能从队伍、统帅、旗帜与周围环境读出局势。我的长期目标是有策略深度、美术成熟、每个阶段都能玩的作品。

## 2　我的工作习惯

用中文交流，技术术语首次出现必须括注英文原词，生僻概念再用白话说明。先看实际代码，尽量直接执行和验证，避免反复让我确认同一件事。我问为什么时先回答原因。不要把讨论、构图预览或其他模型提出的建议说成已完成的功能。

## 3　分工

Codex 主责三维建模、战场美术、动作、镜头、特效、交互和测试，负责把规则结果准确呈现出来。Claude Code 主责玩法思考、底层规则和电脑玩家（AI）设计，讨论前让它直接读对应代码。Gemini 4 Neon 使用 Medium 档做评审（review），优先走我已有的 Google Antigravity / Pro 环境。先核实本机实际可用性，不擅自改用另行计费的接口（API）。工具不可用就说明，不编造评审结果。不要上传密钥、私人对话或未经授权的文件。

## 4　项目位置

GitHub 仓库（repository）为 https://github.com/julius-sk/sanguosha-3d.git ，主分支（branch）为 main。旧电脑已经按我的要求将仓库改为公开，根目录 README 中要求保持私有的文字是早期记录。不要自行改变公开状态。新电脑使用自己的实际路径。

## 5　两台电脑协作

已有项目就先检查 git status -sb、git remote -v、git log -5 --oneline。确认远端正确后运行 git fetch origin。工作区（working tree）干净且分支能快进（fast-forward）时再运行 git pull --ff-only。两边都有改动时先保留现场，不覆盖本地修改，不强制推送。Git 只同步已提交并推送的项目文件，不能恢复聊天或正在运行的对局。本文件也不提供实时会话同步。

## 6　首次启动

使用 Windows x64、Git、Node.js、64 位 Python 3 和 Microsoft Edge。仅在没有本地副本时执行以下前两行。已有副本就从项目根目录开始检查版本。

~~~powershell
git clone https://github.com/julius-sk/sanguosha-3d.git
Set-Location sanguosha-3d
node --version
python --version
Set-Location army-web
node serve.mjs --open
~~~

也可双击 army-web/开始游戏.cmd。保留运行窗口，用它实际打印的本机地址进入，端口（port）会变。项目已包含构建产物（build artifacts），仅试玩通常无需安装网页开发依赖。

## 7　先读哪些资料

从 README.md、army-web/README.md、army-web/CLAUDE.md、army-web/bridge/README.md 开始。再读 army-web 下的《八阵川地形与天候.md》《随机战场讨论纪要.md》《八阵川设计稿.md》《战场设计研究.md》。前两份尤其重要，分别记录现行玩法与下一阶段提案。顺便检查当前目录适用的 AGENTS.md。

## 8　架构边界

保留新月杀 FreeKill 0.5.25 和现有 Lua 扩展。游戏引擎（game engine）负责合法目标、牌、伤害、技能、胜负和隐藏信息。网页客户端（client）负责展示公开状态、收集合法选择并播放效果。不要在 Three.js 中再写一套伤害判定。项目附带的是所需运行文件，完整桌面版另计。

## 9　追一遍真实对局

从 army-web/serve.mjs 的 /turn 请求进入，跟踪 state、start、choose，查看 Python 的 luarun.py 如何启动 bridge/live.lua。继续看 bridge/replay.lua、bridge/terrain.lua 和 FreeKill/FreeKill-release/packages/sgs4v4 下的 mode.lua、rule_util.lua、core.lua、test/harness.lua。查连环伤害时定位 ltk/server/events/hp.lua，查轮次时看 gameflow.lua。检查过期请求、重开、重复点击和隐藏信息的处理。

## 10　四对四的关键约束

主公和三名忠臣对内奸和三名反贼。两位主帅公开，其余身份隐藏。座次只禁止同方四人全部在环上相连，允许同方相邻，原先核对有 62 种合法阵营排列。每席有后备，每队可换两次，每席最多一次。换将后地形仍留在原席位。战场视觉位置不能私自改变规则距离。

## 11　当前可玩范围

一席真人，其余七席由电脑操作。此前提过 379 位武将，这是原项目历史口径，不能当成网页端已完成人工操作验证的人数。检查 H.newRoom 与 SGS4V4_TEST_ALL 的实际设置。当前基础池支持点将、常规出牌、多目标、弃牌、技能询问和部分主动技能。复杂操作仍有电脑代办。未完成八真人联网。

## 12　交互回归

检查反间、离间、制衡、苦肉、仁德、青囊、结姻及消耗牌来源。旧版固定测试用例可见吕布、周瑜、貂蝉，选周瑜并配吕布后可验证英姿和反间。若起始条件已经变化，查测试脚本。检查一席可见自己的手牌和后备，其他席位只显示应公开的信息。

## 13　网页和构建

army-web/war.html、war.css、war-entry.js、muster.js 控制实战页面与点将，theater.js 负责场景。修改源文件后在 army-web 执行 npm.cmd run build:war，生成受版本控制的 war.js。首次开发或依赖变更先 npm.cmd ci。旧演示页才用 npm.cmd run build。不要直接手改压缩后的 war.js。

## 14　统帅和士兵

我最不满意的是玩具感。统帅要有辨识度、立绘、可信的骑姿和体量，近景能看到甲片、衣料、马具的差别。士兵需要真实比例、队列秩序与细微动作差异。先看 cavalry.js 的骑将和马匹骨骼蒙皮（skinning），即模型表面跟随骨骼运动的方式。再看 regiment.js 和 infantry-motion.js。旧版满员每席 8 排 × 10 人，八军同屏要同时保证远景可读和近景质量。

## 15　美术参照

参考《三国志12》的战场构图和军团信息层级、《三国志13》的阵型与士气表达、《三国志14》的地理联系。沿用原创场景和有权使用的素材。上一台电脑查阅过公开资料，不能声称亲自玩过我购买的游戏。现有部分立绘来自用户提供的新月杀目录，进一步发行前需逐项核对许可。

## 16　特效与镜头

mass-effect.js 里看万箭齐发和南蛮入侵，waterways.js 里看水面、雨、河道、堤岸和桥梁。重点检查效果开始、命中、响应、结算、镜头复位是否与事件一致。火攻、铁索、闪电等可继续深化。多目标连续结算时要看得清谁受到影响，不能遮住下一次操作。

## 17　先看实战画面

打开 army-web 下的 command-preview.png、review-preview.png、muster-preview.png、archery-preview.png、savage-preview.png、ford-preview.png、lake-preview.png、tactic-preview.png，再实际运行游戏对照。ford-concept.png 与 lake-concept.png 使用模拟数据（mock data），仅用于构图。不能据此判断随机玩法已经上线。

## 18　当前已实现的战场

经典局默认无地形。旧版点将时可选双渡口或镜湖关，天气按固定次序循环。双渡口为晴、雨，一五滩地，二六林地，三七浅水，四八高地。镜湖关为雨、晴、晴，一五浅水，二六滩地，三七桥面，四八林地。浅水雷伤加一，干林火伤加一，下雨滩地被淹，普通伤害不增加。检查连环时各席本地加成是否被错误传给下一席，并单测减伤与地形加成的先后关系。

## 19　我已确定的核心方向

地图、地形、天气都必须随机，玩家不能操纵这三者。环境改变出牌、留牌、选目标、解除连环的价值。玩家的策略来自适应可见条件。保留环形座次与基础牌局，可以调整三维盘面，让河流、桥面和堤岸一眼可辨。不要给玩家加手动选天气、重抽地形或指定有利地图的功能。

## 20　Claude 讨论到哪里了

旧电脑与本地 Claude Code 有 21 轮真实往返，后续轮次读过项目代码。详见《随机战场讨论纪要.md》。指定的云端会话没有可核验的回复，不计入这 21 轮。新电脑不要假设能够续接旧会话。沿用最后有效结论，并核对被后续推翻的早期假设。若需要进一步讨论，把代码位置、反例和实际结果交给 Claude。

## 21　待验证的随机战场方案

以下是提案。点将前独立抽地图和合格布局，不读取隐藏身份。环境使用单独的随机数流（random number stream），避免改变发牌顺序。天气提前预报一轮，同类最多连续两轮。连河滩地初雨淹，堤后滩地连雨才淹，高地始终安全。晴、初雨、连雨三种状态的易伤席集合必须互不相同，每组两至三席，若有四席则须在环上连续。至少各一处林地、连河滩地和堤后滩地，林地至多两席，滩地合计至多两席。三、七席一侧桥一侧浅水，方向等概率，镜湖关保留中桥。旧讨论枚举得到双渡口 80 种、镜湖关 160 种，正式实现前重新计算并检查 62 种座次。先抽地图再抽布局，别让布局数量无意改变地图概率。

## 22　接手后的验证与交付

在 army-web 中按修改范围执行下列命令。浏览器测试依赖 Edge 和已安装的开发依赖，部分测试会更新图片。先保留修改前的对照图。

~~~powershell
npm.cmd ci
npm.cmd run build:war
python -B ../FreeKill/FreeKill-release/packages/sgs4v4/test/luarun.py bridge/check-terrain.lua
node verify-live.mjs
node verify-live.mjs --terrain
python check-tactics.py
node check-war.cjs --portraits
node check-war.cjs --terrain
node check-effects.cjs
node check-war.cjs
~~~

若我要求继续开发，先建立当前可运行的画面对照，再推进统帅、士兵和地形可读性。让 Claude 结合代码复核随机规则，Codex 负责让地表、天气、预报和结算一致。每轮交付告诉我实际改动、如何进去看、通过了哪些测试、还有哪些未验证。不要把旧电脑曾通过的测试说成本机刚通过。检查 git status 和 git diff，避免夹带私人资料或无关改动。若需要长期维护项目记忆，可另建 PROJECT_MEMORY.md 记录已核实的决策、日期、版本和未完成项。先检查 .gitignore，公开仓库不应包含私人聊天或凭据。
