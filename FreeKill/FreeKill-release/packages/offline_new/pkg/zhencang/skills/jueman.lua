local jueman = fk.CreateSkill{
  name = "cqym__jueman",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["cqym__jueman"] = "蟨蛮",
  [":cqym__jueman"] = "锁定技，每回合结束时，若本回合前两张基本牌的使用者均不为你，你视为使用其中任意张牌；"..
  "若这些牌中只有一张的使用者为你，你摸一张牌。",

  ["#cqym__jueman-use"] = "蟨蛮：你可以视为使用其中任意张牌",

  ["$cqym__jueman1"] = "伤人之蛇蝎，向来善藏行。",
  ["$cqym__jueman2"] = "我不欲伤人，奈何人自伤。",
}

jueman:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(jueman.name) then
      local list = {}
      player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        if #list == 2 then return true end
        local use = e.data
        if use.card.type == Card.TypeBasic then
          table.insert(list, { use.from, use.card.name })
        end
      end, Player.HistoryTurn)
      if #list < 2 then return false end
      local n = 0
      if list[1][1] == player then
        n = n + 1
      end
      if list[2][1] == player then
        n = n + 1
      end
      local names = {}
      if #list > 1 and n == 0 then
        table.insert(names, list[1][2])
        table.insert(names, list[2][2])
      end
      if n == 1 then
        table.insert(names, "draw1")
      end
      if #names > 0 then
        event:setCostData(self, { extra_data = names })
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local names = event:getCostData(self).extra_data
    if #names == 1 then
      player:drawCards(1, jueman.name)
    else
      while not player.dead do
        local use = room:askToUseVirtualCard(player, {
          name = names,
          skill_name = jueman.name,
          prompt = "#cqym__jueman-use",
          extra_data = {
            bypass_times = true,
            extraUse = true,
          },
          cancelable = true,
        })
        if use then
          table.removeOne(names, use.card.name)
        else
          return
        end
      end
    end
  end,
})

return jueman
