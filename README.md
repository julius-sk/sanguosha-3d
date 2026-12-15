# 苍野 · 八阵川

三国题材的三维（3D）四对四卡牌对战。网页呈现军阵、出牌和检阅，新月杀负责规则与七席电脑玩家。此仓库供个人在两台 Windows 电脑上继续开发，请保持私有。

![实战](army-web/command-preview.png)

## 在台式机首次运行

使用 Windows x64、Git、Node.js 和 64 位 Python 3。建议用较短的英文目录存放项目。请用有仓库访问权限的 GitHub 账号登录。首次下载时，在 PowerShell 中运行以下命令。

~~~powershell
git clone https://github.com/julius-sk/sanguosha-3d.git
Set-Location sanguosha-3d
node --version
python --version
Set-Location army-web
node serve.mjs --open
~~~

仓库已经包含构建好的网页和新月杀所需文件。也可双击 army-web 内的「开始游戏.cmd」。启动后保留命令窗口，打开它显示的本机地址。两台电脑各自运行对局，Git 只同步已提交的项目文件，不同步进行中的对局。

## 两台电脑交替开发

每次动手前，在仓库内运行 `git pull --ff-only`。准备修改网页时进入 army-web，首次或依赖更新后运行 `npm.cmd ci`，修改后运行 `npm.cmd run build:war`。修改旧演示页时运行 `npm.cmd run build`。提交时把改过的源码与重新生成的网页一起加入版本库。

在仓库根目录查看 `git status --short`，用 `git add` 加入本次改动的文件，检查 `git diff --cached --stat`，再运行 `git commit -m "描述本次改动"` 和 `git push`。换电脑后先拉取再改。若两端都有独立提交，先处理分歧，勿强制推送。

## 目录和验证

- [网页和操作说明](army-web/README.md)　[地形与天候](army-web/八阵川地形与天候.md)　[随机战场讨论](army-web/随机战场讨论纪要.md)
- [4v4 规则](FreeKill/FreeKill-release/packages/sgs4v4/README.md) 与 [网页连接层](army-web/bridge/README.md)
- 运行 `node verify-live.mjs --terrain` 可验证两张地图。在安装 Microsoft Edge 并运行过 `npm.cmd ci` 后，可运行 `node check-war.cjs`。
- FreeKill/FreeKill-release 只收录本项目需要的新月杀 0.5.25 运行文件、Lua 扩展源码、基础立绘和许可文件，不含完整桌面客户端。参见 [FreeKill 许可](FreeKill/FreeKill-release/LICENSE) 与各扩展自己的许可。立绘等素材来自本机游戏目录，公开发布前需审查使用授权。
