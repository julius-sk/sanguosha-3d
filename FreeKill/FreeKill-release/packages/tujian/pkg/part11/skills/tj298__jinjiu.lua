-- General: 军高顺 (tj298__jungaoshun) / Skill: 禁酒 (tj298__jinjiu)  -- original
-- 「【酒】【杀】对你无效」按「酒【杀】（使用【酒】后的那张【杀】）对你无效」处理。
local S = require "packages.tujian.pkg.summon_util"

local jinjiu = fk.CreateSkill {
  name = "tj298__jinjiu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj298__jinjiu"] = "禁酒",
  [":tj298__jinjiu"] = "锁定技，你的【酒】均视为点数为K的【杀】；【酒】【杀】对你无效；其他角色使用【酒】后，你可以获得其区域内的一张牌。当你令一名角色进入濒死时，你可以发动一次“破营”。",
  ["#tj298__jinjiu-prey"] = "禁酒：你可以获得 %dest 区域内的一张牌",
  ["#tj298__jinjiu-summon"] = "禁酒：你可以发动一次“破营”的召唤效果",
}

jinjiu:addEffect("filter", {
  card_filter = function(self, card, player)
    return player:hasSkill(jinjiu.name) and card.name == "analeptic" and
      table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", card.suit, 13)
  end,
})

jinjiu:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:hasSkill(jinjiu.name) and data.card.trueName == "slash" and
      data.use and (data.use.extra_data or {}).drankBuff
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.nullified = true
  end,
})

jinjiu:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jinjiu.name) and target ~= player and data.card.trueName == "analeptic" and
      not target.dead and not target:isAllNude()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jinjiu.name,
      prompt = "#tj298__jinjiu-prey::" .. target.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, { target = target, flag = "hej", skill_name = jinjiu.name })
    room:obtainCard(player, id, false, fk.ReasonPrey, player, jinjiu.name)
  end,
})

jinjiu:addEffect(fk.EnterDying, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jinjiu.name) and data.damage and data.damage.from == player and
      S.summoners["tj298__poying"] ~= nil and S.canSummon(player.room)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = jinjiu.name, prompt = "#tj298__jinjiu-summon" })
  end,
  on_use = function(self, event, target, player, data)
    S.resummon(player, "tj298__poying")
  end,
})

-- AI：用【酒】的角色是敌人时获得其一张牌；令人濒死后再召唤陷阵营（无代价）总是发动。
jinjiu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt or prompt:startsWith("#tj298__jinjiu-summon") then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]) or 0)
    return to ~= nil and ai:isEnemy(to)
  end,
})

return jinjiu
