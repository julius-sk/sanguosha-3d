
local skill = fk.CreateSkill {
  name = "#lingling_horse_skill",
  attached_equip = "lingling_horse",
}

skill:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(skill.name) then
      return -2
    end
  end,
})

skill:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and player.phase == Player.Start
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = skill.name,
      prompt = "#lingling_horse-choose",
      cancelable = true,
    })[1]
    room:damage {
      from = player,
      to = to,
      damage = 1,
      damageType = fk.ThunderDamage,
      skillName = skill.name,
    }
  end,
})

skill:addEffect(fk.RoundEnd, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(skill.name) and
      table.find(player.room.players, function (p)
        return p.dead
      end) and
      table.find(player:getCardIds("e"), function (id)
        return Fk:getCardById(id).name == skill.attached_equip
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local tos = {}
    for _, p in ipairs(room.players) do
      if p.dead then
        table.insert(tos, p)
      end
    end
    room:sortByAction(tos)
    event:setCostData(self, { tos = tos })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = table.filter(player:getCardIds("e"), function (id)
      return Fk:getCardById(id).name == skill.attached_equip
    end)
    local result = room:askToJointChoice(player, {
      players = event:getCostData(self).tos,
      choices = { "lingling_horse_last", "lingling_horse_next" },
      skill_name = skill.name,
      prompt = "#lingling_horse-choice",
      send_log = true,
    })
    room.logic:getEventsOfScope(GameEvent.Death, 1, function (e)
      local p = e.data.who
      if result[p] then
        local to = result[p] == "lingling_horse_last" and p:getLastAlive() or p:getNextAlive()
        room:moveCardIntoEquip(to, cards, skill.name, true, p)
        room:delay(1200)
      end
    end, Player.HistoryGame)
  end,
})

return skill
