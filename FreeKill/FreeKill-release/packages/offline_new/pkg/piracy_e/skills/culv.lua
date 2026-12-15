
local culv = fk.CreateSkill {
  name = "culv",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["culv"] = "促律",
  [":culv"] = "锁定技，每名角色于回合内使用牌时，若与上一张牌名字数或类型相同，你摸一张牌；"..
  "其回合结束时，若此技能发动过至少三次，其回复1点体力且摸两张牌。",
}

culv:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(culv.name) and target == player.room:getCurrent() then
      local use_events = player.room.logic:getEventsByRule(GameEvent.UseCard, 1, function(e)
        return e.id < player.room.logic:getCurrentEvent().id
      end, 0)
      if #use_events > 0 then
        local use = use_events[1].data
        return use.card.type == data.card.type or use.card:getNameLength() == data.card:getNameLength()
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, culv.name)
  end,
})

culv:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:usedSkillTimes(culv.name, Player.HistoryTurn) > 2 and
      not target.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = target,
      num = 1,
      recoverBy = player,
      skillName = culv.name,
    }
    if not target.dead then
      target:drawCards(2, culv.name)
    end
  end,
})

return culv
