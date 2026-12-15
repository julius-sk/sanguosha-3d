-- General: 木鹿大王 (tj349__muludawang) / Skill: 咒法
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhoufa.lua
local zhoufa = fk.CreateSkill {
  name = "tj349__zhoufa",
}

Fk:loadTranslationTable{
  ["tj349__zhoufa"] = "咒法",
  [":tj349__zhoufa"] = "出牌阶段限一次，你可将一张非基本牌当伤害牌使用，此牌造成的伤害为雷电伤害。",

  ["#tj349__zhoufa"] = "咒法：将一张非基本牌当伤害牌使用，此牌造成伤害改为雷电伤害",

}

zhoufa:addEffect("viewas", {
  prompt = "#tj349__zhoufa",
  pattern = ".",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|.|.|^basic",
  },
  interaction_helper = function(self, player, selected_cards)
    local allNames = {}
    for _, name in ipairs(Fk:getAllCardNames("bt")) do
      local card = Fk.all_card_types[name]
      if card.is_damage_card then
        table.insertIfNeed(allNames, card.name)
      end
    end
    local names = player:getViewAsCardNames(zhoufa.name, allNames, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = allNames }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or Fk.all_card_types[self.interaction.data] == nil then
      return
    end

    return Fk:cloneCard(self.interaction.data, nil, nil, zhoufa.name, cards)
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(zhoufa.name, Player.HistoryPhase) == 0
  end,
  enabled_at_response = Util.FalseFunc,
  enabled_at_nullification = Util.FalseFunc,
})

zhoufa:addEffect(fk.DamageCaused, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      data.card and
      table.contains(data.card.skillNames, zhoufa.name) and
      player.room.logic:damageByCardEffect()
  end,
  on_use = function(self, event, target, player, data)
    data.damageType = fk.ThunderDamage
  end,
})

-- AI: turn the cheapest non-basic hand card into the damage card with the best simulated benefit
zhoufa:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local cards = table.filter(player:getHandlyIds(), function(id)
      return Fk:getCardById(id).type ~= Card.TypeBasic
    end)
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    local best, best_val = nil, 0
    for _, name in ipairs(Fk:getAllCardNames("bt")) do
      local card = Fk:cloneCard(name, nil, nil, self.skill_name, { id })
      if card.is_damage_card and player:canUse(card) and not player:prohibitUse(card) then
        local options = {}
        local n = card:getSkill(player):getMinTargetNum(player)
        if n == 0 then
          options = { {} }
        elseif n == 1 then
          for _, p in ipairs(card:getAvailableTargets(player)) do table.insert(options, { p }) end
        end
        for _, tos in ipairs(options) do
          local sim = #tos > 0 and tos or card:getDefaultTarget(player)
          if #sim > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = sim, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
            if v > best_val then best, best_val = { { id }, tos, name }, v end
          end
        end
      end
    end
    return best, best_val
  end,
})

return zhoufa
