local wd__fenkai = fk.CreateSkill {
  name = "wd__fenkai"
}

Fk:loadTranslationTable{
  ['wd__fenkai'] = '奋慨',
  ['wd__chengming'] = '承命',
  ['#wd__fenkai1-invoke'] = '奋慨：你可以失去1点体力，令对 %dest 使用的【杀】依然生效',
  ['#wd__fenkai2-invoke'] = '奋慨：你可以失去1点体力，防止 %dest 受到的伤害',
  [':wd__fenkai'] = '当你使用的【杀】被抵消时，你可以失去1点体力令此【杀】依然生效。当你或你攻击范围内的角色受到【杀】的伤害时，你可以失去1点体力防止此伤害。',
}

wd__fenkai:addEffect(fk.CardEffectCancelledOut, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(wd__fenkai.name) and data.card and data.card.trueName == "slash" then
      return data.from == player.id
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player:usedSkillTimes("wd__chengming", Player.HistoryGame) == 0 then
      local prompt = "#wd__fenkai1-invoke::" .. data.to
      return player.room:askToSkillInvoke(player, { skill_name = wd__fenkai.name, prompt = prompt })
    else
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:notifySkillInvoked(player, wd__fenkai.name, "offensive")
    room:loseHp(player, 1, wd__fenkai.name)
    return true
  end,
})

wd__fenkai:addEffect(fk.DamageInflicted, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(wd__fenkai.name) and data.card and data.card.trueName == "slash" then
      if player:usedSkillTimes("wd__chengming", Player.HistoryGame) == 0 then
        return target == player or player:inMyAttackRange(target)
      else
        return player:distanceTo(target) < 2
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player:usedSkillTimes("wd__chengming", Player.HistoryGame) == 0 then
      local prompt = "#wd__fenkai2-invoke::" .. target.id
      return player.room:askToSkillInvoke(player, { skill_name = wd__fenkai.name, prompt = prompt })
    else
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:notifySkillInvoked(player, wd__fenkai.name, "defensive")
    room:loseHp(player, 1, wd__fenkai.name)
    return true
  end,
})

return wd__fenkai
