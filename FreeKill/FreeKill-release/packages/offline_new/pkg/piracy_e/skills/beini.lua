
local beini = fk.CreateSkill {
  name = "ofl__beini",
}

Fk:loadTranslationTable{
  ["ofl__beini"] = "悖逆",
  [":ofl__beini"] = "出牌阶段限一次，你可以选择一名其他角色，令其选择一项：1.对你选择的另一名其他角色使用一张伤害牌；"..
  "2.交给你一张非伤害牌。",

  ["#ofl__beini"] = "悖逆：选择两名角色，令前者对后者使用一张伤害牌，否则其交给你一张非伤害牌",
  ["#ofl__beini1"] = "悖逆：选择第二名角色，令 %src 对其使用一张伤害牌，否则 %src 交给你一张非伤害牌",
  ["#ofl__beini2"] = "悖逆：令 %src 对 %dest 使用一张伤害牌，否则 %src 交给你一张非伤害牌",
  ["#ofl__beini-use"] = "悖逆：对 %dest 使用一张伤害牌，否则需交给 %src 一张非伤害牌",
  ["#ofl__beini-give"] = "悖逆：请交给 %src 一张非伤害牌",
}

beini:addEffect("active", {
  anim_type = "offensive",
  prompt = function (self, player, selected_cards, selected_targets)
    if #selected_targets == 0 then
      return "#ofl__beini"
    elseif #selected_targets == 1 then
      return "#ofl__beini1:"..selected_targets[1].id
    elseif #selected_targets == 2 then
      return "#ofl__beini2:"..selected_targets[1].id..":"..selected_targets[2].id
    end
  end,
  card_num = 0,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(beini.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected < 2 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local from, to = effect.tos[1], effect.tos[2]
    local names = table.filter(Fk:getAllCardNames("bt", false, true), function (name)
      return Fk:cloneCard(name).is_damage_card
    end)
    local use = room:askToUseCard(from, {
      pattern = ".|.|.|.|"..table.concat(names, ","),
      prompt = "#ofl__beini-use:"..player.id..":"..to.id,
      extra_data = {
        must_targets = { to.id },
        bypass_distances = true,
        bypass_times = true,
      },
      skill_name = beini.name,
    })
    if use then
      use.extraUse = true
      room:useCard(use)
    else
      local cards = table.filter(from:getCardIds("he"), function (id)
        return not Fk:getCardById(id).is_damage_card
      end)
      if #cards > 0 then
        cards = room:askToCards(from, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = beini.name,
          prompt = "#ofl__beini-give:"..player.id,
          cancelable = false,
        })
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, beini.name, nil, false, from)
      else
        for _, id in ipairs(from:getCardIds("h")) do
          local card = Fk:getCardById(id)
          if card.is_damage_card and from:canUseTo(card, to, { bypass_distances = true, bypass_times = true }) then
            room:useCard{
              from = from,
              tos = { to },
              card = card,
              extraUse = true,
            }
            return
          end
        end
      end
    end
  end,
})

return beini
