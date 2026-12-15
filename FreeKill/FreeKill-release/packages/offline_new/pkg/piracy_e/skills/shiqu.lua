
local shiqu = fk.CreateSkill {
  name = "ofl__shiqu",
}

Fk:loadTranslationTable{
  ["ofl__shiqu"] = "誓驱",
  [":ofl__shiqu"] = "出牌阶段限X次，你可以将X张基本牌当【决斗】使用（X为此技能本回合发动次数+1）。当你使用最后的手牌为伤害牌时，此牌伤害+1。",

  ["#ofl__shiqu"] = "誓驱：你可以将%arg张基本牌当【决斗】使用",
}

shiqu:addEffect("viewas", {
  prompt = function (self, player, selected_cards)
    return "#ofl__shiqu:::"..(player:usedEffectTimes(shiqu.name, Player.HistoryTurn) + 1)
  end,
  handly_pile = true,
  filter_pattern = function (self, player, card_name, selected)
    return {
      min_num = player:usedEffectTimes(self.name, Player.HistoryPhase) + 1,
      max_num = player:usedEffectTimes(self.name, Player.HistoryPhase) + 1,
      pattern = ".|.|.|^equip|.|basic",
    }
  end,
  card_filter = function (self, player, to_select, selected)
    return #selected < player:usedEffectTimes(self.name, Player.HistoryPhase) + 1 and
      table.contains(player:getHandlyIds(), to_select) and
      Fk:getCardById(to_select).type == Card.TypeBasic
  end,
  view_as = function(self, player, cards)
    if #cards ~= player:usedEffectTimes(self.name, Player.HistoryPhase) + 1 then return end
    local card = Fk:cloneCard("duel")
    card.skillName = shiqu.name
    card:addSubcards(cards)
    return card
  end,
})

shiqu:addEffect(fk.PreCardUse, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(shiqu.name) and
      data.card.is_damage_card and not player:isKongcheng() and
      table.every(player:getCardIds("h"), function (id)
        return table.contains(Card:getIdList(data.card), id)
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
  end,
})

return shiqu
