
local miaolue = fk.CreateSkill{
  name = "ofl_shi__miaolue",
}

Fk:loadTranslationTable{
  ["ofl_shi__miaolue"] = "妙略",
  [":ofl_shi__miaolue"] = "回合开始时，你获得两张<a href=':underhanding'>【瞒天过海】</a>；" ..
  "你受到伤害后，摸一张牌并展示之，你可以将此牌当任意一张非装备牌使用。",

  ["#ofl_shi__miaolue-use"] = "妙略：你可以将此牌当任意非装备牌使用",

  ["$ofl_shi__miaolue1"] = "智者通权达变，以解临近之难。",
  ["$ofl_shi__miaolue2"] = "依吾计而行，此患乃除耳。",
}

miaolue:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local miaolue_derivecards = {
      { "underhanding", Card.Heart, 5 },
      { "underhanding", Card.Diamond, 5 },
    }
    local cids = table.filter(room:prepareDeriveCards(miaolue_derivecards, "miaolue_derivecards"), function (id)
      return room:getCardArea(id) == Card.Void or room:getCardArea(id) == Card.DiscardPile
    end)
    if #cids > 0 then
      room:obtainCard(player, cids, false, fk.ReasonJustMove, player, miaolue.name, MarkEnum.DestructIntoDiscard)
    end
  end,
})

miaolue:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = player:drawCards(1, miaolue.name)
    if player.dead or #card < 1 then return end
    card = table.filter(card, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #card < 1 then return end
    player:showCards(card)
    card = table.filter(card, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #card < 1 then return end
    room:askToUseVirtualCard(player, {
      name = Fk:getAllCardNames("btd"),
      skill_name = miaolue.name,
      prompt = "#ofl_shi__miaolue-use",
      cancelable = true,
      card_filter = {
        n = 1,
        cards = card,
      },
    })
  end,
})

return miaolue
