
local yushou = fk.CreateSkill {
  name = "ty__yushou",
}

Fk:loadTranslationTable{
  ["ty__yushou"] = "驭兽",
  [":ty__yushou"] = "你使用【南蛮入侵】时可自选此牌的目标。若你的装备区有【南蛮入侵】：回合结束时你可以视为使用之；"..
  "你使用【南蛮入侵】造成的伤害+1；其他角色计算与你的距离+1。",

  ["#ty__yushou-use"] = "驭兽：你可以视为使用【南蛮入侵】",
  ["#ty__yushou"] = "驭兽：你使用【南蛮入侵】可以自选目标",

  ["$ty__yushou1"] = "",
  ["$ty__yushou2"] = "",
}

yushou:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yushou.name) and
      table.find(player:getCardIds("e"), function (id)
        return Fk:getCardById(id, true).trueName == "savage_assault"
      end) and
      player:canUse(Fk:cloneCard("savage_assault", nil, nil, yushou.name))
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return player:canUseTo(Fk:cloneCard("savage_assault", nil, nil, yushou.name), p)
    end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = #targets,
      prompt = "#ty__yushou-use",
      skill_name = yushou.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useVirtualCard("savage_assault", nil, player, event:getCostData(self).tos, yushou.name)
  end,
})

yushou:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yushou.name) and
      data.card.trueName == "savage_assault" and
      table.find(player:getCardIds("e"), function (id)
        return Fk:getCardById(id, true).trueName == "savage_assault"
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
  end,
})

yushou:addEffect("distance", {
  correct_func = function(self, from, to)
    if to:hasSkill(yushou.name) and
      table.find(to:getCardIds("e"), function (id)
        return Fk:getCardById(id, true).trueName == "savage_assault"
      end) then
      return 1
    end
  end,
})

yushou:addEffect("filter", {
  card_skill_filter = function (self, card, player)
    if player:hasSkill(yushou.name) and card.name == "savage_assault" then
      return "#ty__yushou__savage_assault_skill"
    end
  end,
})

return yushou
