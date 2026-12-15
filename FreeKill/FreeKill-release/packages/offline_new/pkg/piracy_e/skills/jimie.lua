
local jimie = fk.CreateSkill {
  name = "ofl__jimie",
}

Fk:loadTranslationTable{
  ["ofl__jimie"] = "寂灭",
  [":ofl__jimie"] = "结束阶段，你可以对本回合受到过伤害的一名角色造成X点伤害，然后你对其使用牌无次数限制直到游戏结束"..
  "（X为其本回合受到的伤害）。",

  ["#ofl__jimie-choose"] = "寂灭：对一名本回合受到过伤害的角色造成伤害，你本局对其使用牌无次数限制",
}

jimie:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jimie.name) and player.phase == Player.Finish and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return not e.data.to.dead
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = {}
    room.logic:getActualDamageEvents(1, function(e)
      if not e.data.to.dead then
        table.insertIfNeed(targets, e.data.to)
      end
    end, Player.HistoryTurn)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = jimie.name,
      prompt = "#ofl__jimie-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local n = 0
    room.logic:getActualDamageEvents(1, function(e)
      if e.data.to == to then
        n = n + e.data.damage
      end
    end, Player.HistoryTurn)
    room:damage{
      from = player,
      to = to,
      damage = n,
      skillName = jimie.name,
    }
    if not player.dead then
      room:addTableMark(player, jimie.name, to)
    end
  end,
})

jimie:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark(jimie.name), to)
  end,
})

return jimie
