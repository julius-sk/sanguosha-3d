-- 魔周瑜 (tj186__mozhouyu) / 劫火 (tj186__jiehuo)
-- original

local tj186__jiehuo = fk.CreateSkill {
  name = "tj186__jiehuo",
  tags = { Skill.Quest },
}

Fk:loadTranslationTable{
  ["tj186__jiehuo"] = "劫火",
  [":tj186__jiehuo"] = "使命技，回合开始时，你可以令场上下次出现的伤害改为3点火焰伤害。失败：若伤害来源不为你，你减1点体力上限。",

  ["#tj186__jiehuo-invoke"] = "劫火：你可以令场上下次出现的伤害改为3点火焰伤害",
  ["@@tj186__jiehuo"] = "劫火",
}

tj186__jiehuo:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj186__jiehuo.name) and
      player:getQuestSkillState(tj186__jiehuo.name) == nil and
      player:getMark("@@tj186__jiehuo") == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj186__jiehuo.name,
      prompt = "#tj186__jiehuo-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj186__jiehuo", 1)
  end,
})

-- the next damage in the game becomes 3 fire damage
tj186__jiehuo:addEffect(fk.DamageInflicted, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("@@tj186__jiehuo") > 0 and data.damage > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj186__jiehuo", 0)
    if data.damage ~= 3 then
      data:changeDamage(3 - data.damage)
    end
    data.damageType = fk.FireDamage
    if data.from ~= player and player:hasSkill(tj186__jiehuo.name, true) and
      player:getQuestSkillState(tj186__jiehuo.name) == nil then
      -- quest failed
      room:updateQuestSkillState(player, tj186__jiehuo.name, true)
      room:changeMaxHp(player, -1)
    end
  end,
})

tj186__jiehuo:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "@@tj186__jiehuo", 0)
end)

-- AI：手里有能马上打出的伤害牌且场上有敌人时才发动（下一次伤害最好由自己造成，否则减体力上限）。
tj186__jiehuo:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    if not table.find(ai.room.alive_players, function(p) return ai:isEnemy(p) end) then return false end
    return table.find(player:getCardIds("h"), function(id)
      local c = Fk:getCardById(id)
      return c.is_damage_card and player:canUse(c)
    end) ~= nil
  end,
})

return tj186__jiehuo
