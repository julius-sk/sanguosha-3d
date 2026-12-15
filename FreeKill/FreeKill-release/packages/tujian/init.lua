-- SPDX-License-Identifier: GPL-3.0-or-later
-- tujian: the group's own DIY generals (三国杀 DIY 武将图鉴) for FreeKill.
-- Each finished batch lives in pkg/partNN/{generals.lua, skills/*.lua}.
local extension = Package:new("tujian")
extension.extensionName = "tujian"

Fk:loadTranslationTable{ ["tujian"] = "图鉴" }

local parts = { "part00", "part02", "part03", "part04", "part05", "part01", "part06", "part07", "part08", "part09", "part10", "part11", "part12", "part13" }
-- 开发用：环境变量 TUJIAN_EXTRA_PART=partNN 时额外加载一个还没正式启用的包（只影响设了该变量的测试进程）
-- 包加载时沙箱里的 os 没有 getenv，fk.os 还没准备好，原始的 os 在 __os 里
local raw_os = rawget(_G, "__os") or (fk and fk.os) or os
local extra_part = raw_os and raw_os.getenv and raw_os.getenv("TUJIAN_EXTRA_PART")
if extra_part and extra_part ~= "" and not table.contains(parts, extra_part) then
  table.insert(parts, extra_part)
end
for _, part in ipairs(parts) do
  extension:loadSkillSkelsByPath("./packages/tujian/pkg/" .. part .. "/skills")
  require("packages.tujian.pkg." .. part .. ".generals")(extension)
end

local cards = require "packages.tujian.pkg.cards"
require "packages.tujian.pkg.lines" -- 技能/阵亡台词（tools/gen_lines.py 生成）

return { extension, cards }
