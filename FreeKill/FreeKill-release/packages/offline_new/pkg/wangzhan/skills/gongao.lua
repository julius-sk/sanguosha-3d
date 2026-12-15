
local gongao = fk.CreateSkill {
  name = "wzzz__gongao",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) > 0 then
      return "wzzz__gongao_inner"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__gongao"] = "功獒",
  [":wzzz__gongao"] = "锁定技，每名角色限一次，当一名其他角色第一次进入濒死状态时，你加1点体力上限并回复1点体力。",

  [":wzzz__gongao_inner"] = "锁定技，当其他角色死亡后，你加1点体力上限并回复1点体力。",

  ["$wzzz__gongao1"] = "罪恶昭彰，当受此果！",
  ["$wzzz__gongao2"] = "杀敌建功，步步高升！",
}

gongao:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(gongao.name) and target ~= player and player:getMark(gongao.name) == 0 then
      local dying_events =  player.room.logic:getEventsOfScope(GameEvent.Dying, 1, function (e)
        return e.data.who == target
      end, Player.HistoryGame)
      return #dying_events == 1 and dying_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if not player.dead then
      room:recover{
        num = 1,
        who = player,
        recoverBy = player,
        skillName = gongao.name,
      }
    end
  end,
})

gongao:addEffect(fk.Deathed, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(gongao.name) and target ~= player and
      player:getMark(gongao.name) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if not player.dead then
      room:recover{
        num = 1,
        who = player,
        recoverBy = player,
        skillName = gongao.name,
      }
    end
  end,
})

return gongao
