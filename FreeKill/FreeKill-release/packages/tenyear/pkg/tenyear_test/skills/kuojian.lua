
local kuojian = fk.CreateSkill {
  name = "kuojian",
}

Fk:loadTranslationTable{
  ["kuojian"] = "扩谏",
  [":kuojian"] = "出牌阶段限一次，你可以将任意张不同花色的牌当【无中生有】使用，此【无中生有】摸牌数+X（X为你以此法使用的花色数）。",

  ["#kuojian"] = "扩谏：将任意张不同花色的牌当一张【无中生有】使用，额外摸花色数的牌",

  ["$kuojian1"] = "",
  ["$kuojian2"] = "",
}

kuojian:addEffect("viewas", {
  anim_type = "drawcard",
  prompt = "#kuojian",
  card_filter = function(self, player, to_select, selected)
    return not table.find(selected, function (id)
      return Fk:getCardById(to_select):compareSuitWith(Fk:getCardById(id))
    end)
  end,
  view_as = function(self, player, cards)
    if #cards == 0 then return end
    local card = Fk:cloneCard("ex_nihilo")
    card.skillName = kuojian.name
    card:addSubcards(cards)
    return card
  end,
  enabled_at_play = function (self, player)
    return player:usedSkillTimes(kuojian.name, Player.HistoryPhase) == 0
  end,
})

kuojian:addEffect(fk.BeforeDrawCard, {
  can_refresh = function(self, event, target, player, data)
    if target == player and data.skillName == "ex_nihilo_skill" and data.num > 0 then
      local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      return effect_event and effect_event.data.card and
        table.contains(effect_event.data.card.skillNames, kuojian.name)
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
    if effect_event then
      data.num = data.num + #Card:getIdList(effect_event.data.card)
    end
  end,
})

return kuojian
