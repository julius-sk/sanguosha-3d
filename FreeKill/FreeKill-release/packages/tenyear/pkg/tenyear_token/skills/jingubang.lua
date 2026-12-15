
local skill = fk.CreateSkill {
  name = "jingubang_skill&",
  attached_equip = "jingubang",
}

skill:addEffect("active", {
  prompt = "#jingubang_skill&",
  card_num = 0,
  target_num = 0,
  interaction = UI.Spin { from = 1, to = 4 },
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:broadcastSkillInvoke("ruyi")
    room:setPlayerMark(player, "jingubang", self.interaction.data)
  end,
})

skill:addEffect("targetmod", {
  bypass_times = function(self, player, sk, scope, card)
    return player:hasSkill(skill.name) and player:getMark("jingubang") <= 1 and card and
      card.trueName == "slash" and scope == Player.HistoryPhase
  end,
})

skill:addEffect(fk.AfterCardUseDeclared, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card.trueName == "slash" and
      (player:getMark("jingubang") == 2 or player:getMark("jingubang") == 3)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    if player:getMark("jingubang") == 2 then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    elseif player:getMark("jingubang") == 3 then
      data:setDisresponsive()
    end
  end,
})

skill:addEffect(fk.AfterCardTargetDeclared, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      data.card.trueName == "slash" and
      player:getMark("jingubang") == 4 and #data:getExtraTargets() > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = data:getExtraTargets(),
      min_num = 1,
      max_num = 1,
      prompt = "#jingubang-choose:::"..data.card:toLogString(),
      skill_name = skill.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:addTarget(event:getCostData(self).tos[1])
  end,
})

return skill
