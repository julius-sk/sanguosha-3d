-- General: tj115__mouxushu (谋徐庶)  Skill: 潜心
-- adapted from standard_ex/pkg/general/skills/qianxin.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：觉醒条件是累计造成两次伤害；不减体力上限；另获得三张【影】（utility 包的 getShade）。

local qianxin = fk.CreateSkill{
  name = "tj115__qianxin",
  related_skills = { "tj115__jianyan" },
  tags = { Skill.Wake },
}

local U = require "packages.utility.utility"

Fk:loadTranslationTable{
  ["tj115__qianxin"] = "潜心",
  [":tj115__qianxin"] = "觉醒技，当你造成两次伤害后，你获得“荐言”和三张【影】。",

  ["@tj115__qianxin"] = "潜心",
}

qianxin:addEffect(fk.Damage, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianxin.name) and
      player:usedSkillTimes(qianxin.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player:getMark("@tj115__qianxin") >= 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@tj115__qianxin", 0)
    room:handleAddLoseSkills(player, "tj115__jianyan")
    if player.dead then return end
    room:moveCardTo(U.getShade(room, 3), Card.PlayerHand, player, fk.ReasonJustMove, qianxin.name, nil, true, player)
  end,
})

-- 记录造成伤害的次数（先于上面的觉醒判断）
qianxin:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianxin.name, true) and
      player:usedSkillTimes(qianxin.name, Player.HistoryGame) == 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj115__qianxin", 1)
  end,
})

return qianxin
