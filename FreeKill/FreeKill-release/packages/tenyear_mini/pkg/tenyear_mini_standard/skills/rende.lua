
local rende = fk.CreateSkill{
  name = "ty_m__rende",
}

Fk:loadTranslationTable{
  ["ty_m__rende"] = "仁德",
  [":ty_m__rende"] = "出牌阶段，你可以将任意张手牌交给一名其他角色（每名角色限一次）。"..
  "每阶段你以此法给出第二张牌时，你可以视为使用一张基本牌，若此时你给出的牌超过两张，此基本牌的伤害或回复数值+1。",

  ["#ty_m__rende"] = "仁德：将任意张手牌交给一名角色，若此阶段交出达到两张，你可以视为使用一张基本牌",
  ["#ty_m__rende-use"] = "仁德：你可以视为使用一张基本牌",

  ["$ty_m__rende1"] = "",
  ["$ty_m__rende2"] = "",
}

rende:addEffect("active", {
  anim_type = "support",
  min_card_num = 1,
  target_num = 1,
  prompt = "#ty_m__rende",
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not table.contains(player:getTableMark("ty_m__rende-phase"), to_select.id)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = table.simpleClone(effect.cards)
    room:addTableMark(player, "ty_m__rende-phase", target.id)
    local n = player:getMark("ty_m__rende_num-phase")
    room:moveCardTo(cards, Player.Hand, target, fk.ReasonGive, rende.name, nil, false, player)
    room:addPlayerMark(player, "ty_m__rende_num-phase", #cards)
    if n < 2 and n + #cards >= 2 then
      cards = room:getUniversalCards("b")
      local use = room:askToUseRealCard(player, {
        pattern = cards,
        skill_name = rende.name,
        prompt = "#ty_m__rende-use",
        extra_data = {
          bypass_times = false,
          extraUse = false,
          expand_pile = cards,
        },
        cancelable = true,
        skip = true,
      })
      if use then
        local card = Fk:cloneCard(use.card.name)
        card.skillName = rende.name
        if #effect.cards > 2 then
          if use.card.is_damage_card then
            use.additionalDamage = 1
          else
            use.additionalRecover = 1
          end
        end
        use.card = card
        room:useCard(use)
      end
    end
  end,
})

return rende
