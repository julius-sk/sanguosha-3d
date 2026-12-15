
local jianxiong = fk.CreateSkill{
  name = "ofl_skzz__jianxiong",
}

Fk:loadTranslationTable{
  ["ofl_skzz__jianxiong"] = "奸雄",
  [":ofl_skzz__jianxiong"] = "当你受到伤害后，你可以摸一张牌并获得造成此伤害的牌；你受到过伤害的回合结束时，你可以使用一张手牌。",

  ["#ofl_skzz__jianxiong-use"] = "奸雄：你可以使用一张手牌",

  ["$ofl_skzz__jianxiong1"] = "临碣石，观沧海，终叹将成！",
  ["$ofl_skzz__jianxiong2"] = "遁濮阳，渡淯水，志在四海！",
}

jianxiong:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jianxiong.name)
    if not player.dead and data.card and player.room:getCardArea(data.card) == Card.Processing then
      player.room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, jianxiong.name, nil, true, player)
    end
  end,
})

jianxiong:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(jianxiong.name) and
      #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.to == player
      end, Player.HistoryTurn) > 0 and
      #player:getHandlyIds() > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local use = room:askToPlayCard(player, {
      skill_name = jianxiong.name,
      pattern = ".|.|.|hand",
      prompt = "#ofl_skzz__jianxiong-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
      },
      skip = true,
    })
    if use then
      use.extraUse = true
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

return jianxiong
