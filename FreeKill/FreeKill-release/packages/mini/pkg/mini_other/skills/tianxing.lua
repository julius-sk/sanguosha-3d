
local tianxing = fk.CreateSkill {
  name = "mini__tianxing",
}

Fk:loadTranslationTable{
  ["mini__tianxing"] = "天行",
  [":mini__tianxing"] = "准备阶段，你亮出牌堆顶的两张牌，然后获得其中一种花色的所有牌。当你造成或受到属性伤害后，此技能亮出的牌数+1（至多为5）。",

  ["#mini__tianxing-prey"] = "天行：获得其中一种花色的所有牌",
  ["@[suits]mini__tianxing-round"] = "天行",
  ["@mini__tianxing"] = "天行",

  ["$mini__tianxing1"] = "帝皇铠甲，合体！",
  ["$mini__tianxing2"] = "五圣必杀！",
}

tianxing:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianxing.name) and player.phase == Player.Start
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:getNCards(2 + player:getMark("@mini__tianxing"))
    room:turnOverCardsFromDrawPile(player, cards, tianxing.name)
    local suits = {}
    for _, id in ipairs(cards) do
      table.insertIfNeed(suits, Fk:getCardById(id):getSuitString(true))
    end
    local choice = room:askToViewCardsAndChoice(player, {
      cards = cards,
      choices = suits,
      skill_name = tianxing.name,
      prompt = "#mini__tianxing-prey",
    })
    local ids = table.filter(cards, function (id)
      return Fk:getCardById(id):getSuitString(true) == choice
    end)
    room:addTableMarkIfNeed(player, "@[suits]mini__tianxing-round", Fk:getCardById(ids[1]).suit)
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, tianxing.name, nil, true, player)
    room:cleanProcessingArea(cards)
  end,
})

local spec = {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(tianxing.name) and
      data.damageType ~= fk.NormalDamage and player:getMark("@mini__tianxing") < 3
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@mini__tianxing", 1)
  end,
}
tianxing:addEffect(fk.Damage, spec)
tianxing:addEffect(fk.Damaged, spec)

return tianxing
