
local jiang = fk.CreateSkill {
  name = "ofl_ex__jiang",
}

Fk:loadTranslationTable{
  ["ofl_ex__jiang"] = "激昂",
  [":ofl_ex__jiang"] = "当一名角色使用【决斗】或红色【杀】指定目标后，你可以与其各摸一张牌。你点数为K的牌均视为【杀】。",

  ["#ofl_ex__jiang-invoke"] = "激昂：是否与 %dest 各摸一张牌？",
}

jiang:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiang.name) and data.firstTarget and
      ((data.card.trueName == "slash" and data.card.color == Card.Red) or data.card.name == "duel")
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jiang.name,
      prompt = "#ofl_ex__jiang-invoke::"..target.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jiang.name)
    if not target.dead then
      target:drawCards(1, jiang.name)
    end
  end,
})

jiang:addEffect("filter", {
  anim_type = "offensive",
  card_filter = function(self, card, player, isJudgeEvent)
    return player:hasSkill(jiang.name) and card.number == 13 and table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", card.suit, card.number)
  end,
})

return jiang
