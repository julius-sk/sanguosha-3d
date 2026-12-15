-- General: 乐邹氏 (tj288__lezoushi) / Skill: 祸水 (tj288__huoshui)
-- original
local huoshui = fk.CreateSkill {
  name = "tj288__huoshui",
}

Fk:loadTranslationTable{
  ["tj288__huoshui"] = "祸水",
  [":tj288__huoshui"] = "你的回合外，其他角色对你使用的基本牌或普通锦囊牌结算后，若你的手牌数不小于体力值，你可将一张手牌当此牌对该角色使用。",

  ["#tj288__huoshui-use"] = "祸水：你可以将一张手牌当【%arg】对 %dest 使用",
}

huoshui:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huoshui.name) and target ~= player and not target.dead and
      player.room.current ~= player and table.contains(data.tos, player) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      not player:isKongcheng() and player:getHandcardNum() >= player.hp
  end,
  on_cost = function(self, event, target, player, data)
    local use = player.room:askToUseVirtualCard(player, {
      name = data.card.name,
      skill_name = huoshui.name,
      prompt = "#tj288__huoshui-use::"..target.id..":"..data.card.name,
      cancelable = true,
      card_filter = {
        n = 1,
        cards = player:getCardIds("h"),
      },
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
        exclusive_targets = { target.id },
      },
      skip = true,
    })
    if use and table.contains(use.tos, target) then
      event:setCostData(self, { tos = { target }, extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

-- AI (virtual_viewas asked inside on_cost): turn one of my two cheapest hand cards (no peach) into the same card
-- back at the user, if that is worth more than the card
huoshui:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      ai:selectCard(cards[i], true)
      local card = ai:getSelectedCard()
      if card then
        for _, p in ipairs(ai:getEnabledTargets()) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = { p }, card = card }
          end) - 30
          if v > best_val then best, best_val = { { cards[i] }, { p } }, v end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(cards[i], false)
    end
    return best, best_val
  end,
})

return huoshui
