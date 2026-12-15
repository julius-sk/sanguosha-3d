
local cuifeng = fk.CreateSkill {
  name = "m_shi__cuifeng",
}

Fk:loadTranslationTable{
  ["m_shi__cuifeng"] = "摧锋",
  [":m_shi__cuifeng"] = "每轮限两次，每回合结束时，你可以视为对当前回合角色使用一张伤害值+X的【决斗】（X为本回合所有角色打出【杀】的次数）。",

  ["#m_shi__cuifeng-invoke"] = "摧锋：你可以视为对 %dest 使用【决斗】",

  ["$m_shi__cuifeng1"] = "纵对千军万马，云亦独往矣！",
  ["$m_shi__cuifeng2"] = "冲阵斩将者，常山赵子龙也！",
  ["$m_shi__cuifeng3"] = "凡吾枪所向，必一往无前！",
  ["$m_shi__cuifeng4"] = "七破绝境，此枪砥砺更利！",
}

cuifeng:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(cuifeng.name) and
      player:usedSkillTimes(cuifeng.name, Player.HistoryRound) < 2 and
      not target.dead and player:canUseTo(Fk:cloneCard("duel", nil, nil, cuifeng.name), target)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = cuifeng.name,
      prompt = "#m_shi__cuifeng-invoke::"..target.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:useVirtualCard("duel", nil, player, target, cuifeng.name)
  end,
})

cuifeng:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and
      data.card and table.contains(data.card.skillNames, cuifeng.name)
  end,
  on_use = function (self, event, target, player, data)
    local n = #player.room.logic:getEventsOfScope(GameEvent.RespondCard, 999, function (e)
      return e.data.card.trueName == "slash"
    end, Player.HistoryTurn)
    if n > 0 then
      data:changeDamage(n)
    end
  end,
})

return cuifeng
