
local wangshim = fk.CreateSkill({
  name = "wangshim",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["wangshim"] = "往事",
  [":wangshim"] = "锁定技，敌方角色的回合开始时，你令其于本回合不能使用或打出类型与牌堆顶牌相同的牌。",

  ["@wangshim-turn"] = "往事",

  ["$wangshim"] = "红尘往事，再无牵挂。",
}

wangshim:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(wangshim.name) and
      player:isEnemy(target)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:getNCards(1)
    room:setPlayerMark(player, "@wangshim-turn", Fk:getCardById(card[1]):getTypeString())
    room:addTableMarkIfNeed(target, "wangshim-turn", Fk:getCardById(card[1]).type)
  end,
})

wangshim:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return card and table.contains(player:getTableMark("wangshim-turn"), card.type)
  end,
  prohibit_response = function (self, player, card)
    return card and table.contains(player:getTableMark("wangshim-turn"), card.type)
  end,
})

return wangshim
