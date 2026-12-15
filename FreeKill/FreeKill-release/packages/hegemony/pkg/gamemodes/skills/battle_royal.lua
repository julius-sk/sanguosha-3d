
local battleRoyal = fk.CreateSkill{
  name = "battle_royal&",
  mode_skill = true,
}

battleRoyal:addEffect("viewas", {
  mute = true,
  pattern = "slash,jink",
  prompt = "#battle_royal&",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = "peach",
  },
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    return UI.CardNameBox {
      choices = player:getViewAsCardNames(battleRoyal.name, { "slash", "jink" }),
      all_choices = { "slash", "jink" },
    }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, battleRoyal.name, cards)
  end,
  enabled_at_play = function(self, player)
    if player:getMark("_heg__BattleRoyalMode_ignore") ~= 0 then return false end
    return table.find(player:getHandlyIds(true), function (id)
      return Fk:getCardById(id).trueName == "peach"
    end)
  end,
  enabled_at_response = function(self, player)
    if player:getMark("_heg__BattleRoyalMode_ignore") ~= 0 then return false end
    return table.find(player:getHandlyIds(true), function (id)
      return Fk:getCardById(id).trueName == "peach"
    end)
  end,
})

battleRoyal:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if player:hasSkill(battleRoyal.name, true) and
      card and card.trueName == "peach" and #card.skillNames == 0 and
      player:getMark("_heg__BattleRoyalMode_ignore") == 0 then
      local subcards = Card:getIdList(card)
      return #subcards > 0 and table.every(subcards, function(id)
        return table.contains(player:getHandlyIds(true), id)
      end)
    end
  end
})

Fk:loadTranslationTable{
  ["battle_royal&"] = "鏖战",
  [":battle_royal&"] = "非转化的【桃】只能当【杀】或【闪】使用或打出。",
  ["#battle_royal&"] = "鏖战阶段，【桃】只能当【杀】或【闪】使用或打出。",

  ["_heg__BattleRoyalMode_ignore"] = "无视鏖战",
}

return battleRoyal
