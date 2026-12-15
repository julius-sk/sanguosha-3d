local dawu = fk.CreateSkill {
  name = "ofl__dawu",
}

Fk:loadTranslationTable{
  ["ofl__dawu"] = "大雾",
  [":ofl__dawu"] = "回合结束时，你可以移去任意张“星”并选择等量名角色，若如此做，直到你下个回合开始前，这些角色受到非雷电伤害时，"..
  "你防止此伤害并摸等同于你“星”数量的牌。",

  ["#ofl__dawu-invoke"] = "大雾：移去任意张“星”并选择等量角色，其受到非雷电伤害时防止之且你摸“星”数的牌",

  ["$ofl__dawu1"] = "大雾漫漫，唯惧天雷。",
  ["$ofl__dawu2"] = "锦囊妙计，保卿平安。",
}

dawu:addEffect(fk.TurnEnd, {
  anim_type = "defensive",
  expand_pile = "$star",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dawu.name) and #player:getPile("$star") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player,{
      min_num = 1,
      max_num = #player:getPile("$star"),
      min_card_num = 1,
      max_card_num = #player:getPile("$star"),
      targets = room.alive_players,
      skill_name = dawu.name,
      pattern = tostring(Exppattern{ id = player:getPile("$star") }),
      expand_pile = "$star",
      equal = true,
      prompt = "#ofl__dawu-invoke",
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      room:addPlayerMark(p, "@@dawu")
    end
    room:setPlayerMark(player, "_dawu", table.map(event:getCostData(self).tos, Util.IdMapper))
    room:moveCardTo(event:getCostData(self).cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, dawu.name)
  end,
})

dawu:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(dawu.name) and target:getMark("@@dawu") > 0 and
      data.damageType ~= fk.ThunderDamage and table.contains(player:getTableMark("_dawu"), target.id)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
    if #player:getPile("$star") > 0 then
      player:drawCards(#player:getPile("$star"), dawu.name)
    end
  end
})

local spec = {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("_dawu") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, id in ipairs(player:getMark("_dawu")) do
      room:removePlayerMark(room:getPlayerById(id), "@@dawu")
    end
    room:setPlayerMark(player, "_dawu", 0)
  end,
}
dawu:addEffect(fk.TurnStart, spec)
dawu:addEffect(fk.Death, spec)

return dawu
