-- 姬神弓：当你使用【杀】对目标角色造成伤害时，你可以获得其装备区里的一张牌。
-- （用户 2026-12-14 改规则：不再防止伤害，伤害照常造成。）
local skill = fk.CreateSkill {
  name = "#jishen_bow_skill",
  attached_equip = "jishen_bow",
}

Fk:loadTranslationTable{
  ["#jishen_bow_skill"] = "姬神弓",
  ["#jishen_bow-invoke"] = "姬神弓：你可以获得 %dest 装备区里的一张牌（伤害照常造成）",
}

skill:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card and data.card.trueName == "slash" and data.by_user and not data.chain and
      not data.to.dead and #data.to:getCardIds("e") > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = "#jishen_bow-invoke::" .. data.to.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = data.to,
      flag = "e",
      skill_name = skill.name,
    })
    room:obtainCard(player, id, true, fk.ReasonPrey, player, skill.name)
  end,
})

-- AI：拿敌人的装备总是赚；队友的不拿（伤害本来就要打出去，拿走队友装备只会更亏）
skill:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")
    local to = tonumber(parts[3]) and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and not ai:isFriend(to)
  end,
})

return skill
