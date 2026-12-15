local aosi = fk.CreateSkill {
  name = "mini__aosi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["mini__aosi"] = "骜肆",
  [":mini__aosi"] = "锁定技，当你于出牌阶段对一名在你攻击范围内的角色造成伤害后，你于此阶段对其使用牌无次数限制，然后若这是你本回合首次造成伤害，你回复1点体力。",

  ["@@mini__aosi-phase"] = "骜肆",

  ["$mini__aosi1"] = "汝等朽木，焉可为吾之明主？！",
  ["$mini__aosi2"] = "舐刀吮血，杀人如麻！",
}

aosi:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(aosi.name) and player.phase == Player.Play and
        data.to:getMark("@@mini__aosi-phase") == 0 and not data.to.dead and player:inMyAttackRange(data.to)
  end,
  on_cost = function(self, event, target, player, data)
    local recover = false
    if player:isWounded() and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 then
      local turn_event = player.room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
      if turn_event == nil then return end
      local damage_events = player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == target
      end, Player.HistoryTurn)
      if #damage_events == 1 and damage_events[1].data == data then
        recover = true
      end
    end
    event:setCostData(self, { tos = { data.to }, to_recover = recover })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(data.to, "@@mini__aosi-phase", 1)
    room:addTableMark(player, "mini__aosi-phase", data.to.id)
    local recover = event:getCostData(self).to_recover
    if recover then
      room:recover{
        who = player,
        num = 1,
        skillName = aosi.name,
        recoverBy = player,
      }
    end
  end,
})
aosi:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark("mini__aosi-phase"), to.id)
  end,
})

return aosi
