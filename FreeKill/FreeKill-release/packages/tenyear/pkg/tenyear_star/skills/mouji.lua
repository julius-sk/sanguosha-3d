
local mouji = fk.CreateSkill{
  name = "mouji",
}

Fk:loadTranslationTable{
  ["mouji"] = "谋济",
  [":mouji"] = "每个回合结束时，你摸两张牌。你使用以此法获得的锦囊牌无距离限制且不能被响应。",

  ["@@mouji-inhand"] = "谋济",
}

mouji:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mouji.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, mouji.name, nil, "@@mouji-inhand")
  end,
})

mouji:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and
      data.card.type == Card.TypeTrick and data.card:getMark("@@mouji-inhand") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data:setDisresponsive(table.simpleClone(player.room.players))
  end,
})

mouji:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and card.type == Card.TypeTrick and card:getMark("@@mouji-inhand") > 0
  end,
})

return mouji
