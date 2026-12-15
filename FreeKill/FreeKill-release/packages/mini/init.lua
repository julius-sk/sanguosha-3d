-- SPDX-License-Identifier: GPL-3.0-or-later

local prefix = "packages.mini.pkg."

local minisp = require (prefix .. "minisp")
local mini_ambition = require (prefix .. "mini_ambition")
local mini_extreme = require (prefix .. "mini_extreme")
local mini_shzl = require (prefix .. "mini_shzl")
local mini_yj = require (prefix .. "mini_yj")
local mini_re = require (prefix .. "mini_re")
local mini_other = require (prefix .. "mini_other")

local mini_token = require (prefix .. "mini_token")

Fk:loadTranslationTable {
  ["mini"] = "小程序",

  ["RhymeSkill"] = "<b>韵律技：</b><br>一种特殊的技能，分为“平”和“仄”两种状态。游戏开始时，韵律技处于“平”状态；满足“转韵”条件后，"..
  "韵律技会转换到另一个状态，且重置技能发动次数。",
  ["mini_moulue"] = "<b>谋略值：</b><br>谋略值上限为5，有谋略值的角色拥有技能<a href=':miaoji'>〖妙计〗</a>。",
  ["zhuluPindian"] = "<b>逐鹿：</b><br>即“共同拼点”，所有目标角色一起拼点，至多有一个胜者，点数最大者有多人时视为无胜者。",
  ["ForceSkill"] = "<b>奋武技：</b><br>每轮使用次数为（本轮你造成和受到的伤害值）+1，且至多为5。",
  ["AmbitionSkill"] = "<b>移志技：</b><br>具有“昔”和“今”两种技能状态及其对应效果，同一时间只有一种效果生效；移志技初始处于“昔”状态，" ..
  "当你执行此技能的“移志”后，会将此技能的状态切换为另一种状态。如无额外说明，每局游戏仅可执行一次“移志”。",
  ["#StormOption"] = "<b>强攻：</b><br>选择强攻后，先执行强攻效果，然后依次执行其余选项，执行完毕后，须选择除强攻外的一项删除。" ..
  "若选项仅剩强攻和另一项，无法选择强攻。",
  ["StormOption"] = "强攻",
  ["GrowUpSkill"] = "<b>成器（X）：</b><br>X为该技能本局游戏发动次数上限。成器技每次发动后，必须满足“进学”条件，才可继续发动。",
}

return {
  minisp,
  mini_ambition,
  mini_extreme,
  mini_shzl,
  mini_yj,
  mini_re,
  mini_other,

  mini_token,
}
