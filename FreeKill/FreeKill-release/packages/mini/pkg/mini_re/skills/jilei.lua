local jilei = fk.CreateSkill {
  name = "mini__jilei",
}

Fk:loadTranslationTable{
  ["mini__jilei"] = "鸡肋",
  [":mini__jilei"] = "当你受到伤害后，你可以声明一种牌的类别，伤害来源不能使用或打出你声明的此类手牌直到其下回合开始。",

  ["#mini__jilei-invoke"] = "鸡肋：声明一种类别，%dest 不能使用或打出该类别的手牌直到其下回合开始",
  ["@mini__jilei"] = "鸡肋",
}

jilei:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jilei.name) and data.from and not data.from.dead
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(
      player,
      {
        choices = { "basic", "trick", "equip", "Cancel" },
        skill_name = jilei.name,
        prompt = "#mini__jilei-invoke::"..data.from.id,
      }
    )
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { data.from }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:addTableMarkIfNeed(data.from, "@mini__jilei", choice .. "_char")
  end,
})

jilei:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@mini__jilei") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@mini__jilei", 0)
  end,
})

jilei:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if table.contains(player:getTableMark("@mini__jilei"), card:getTypeString() .. "_char") then
      local subcards = card:isVirtual() and card.subcards or { card.id }
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
  prohibit_response = function(self, player, card)
    if table.contains(player:getTableMark("@mini__jilei"), card:getTypeString() .. "_char") then
      local subcards = card:isVirtual() and card.subcards or { card.id }
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
})

return jilei
