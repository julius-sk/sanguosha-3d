
local moxie = fk.CreateSkill {
  name = "mini__moxie",
}

Fk:loadTranslationTable{
  ["mini__moxie"] = "默写",
  [":mini__moxie"] = "出牌阶段限一次，你可以视为使用一张与“文章”同名的基本牌或者普通锦囊牌。",

  ["#mini__moxie"] = "默写：视为使用一张“文章”同名牌",
}

moxie:addEffect("viewas", {
  prompt = "#mini__moxie",
  filter_pattern = function (self, player, card_name, selected_cards)
    return {
      max_num = 0,
      min_num = 0,
      pattern = ".",
    }
  end,
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    local all_names = {}
    for _, id in ipairs(player:getPile("mini__wenzhang")) do
      local card = Fk:getCardById(id)
      if card.type == Card.TypeBasic or card:isCommonTrick() then
        table.insertIfNeed(all_names, card.trueName)
      end
    end
    return UI.CardNameBox {
      choices = player:getViewAsCardNames(moxie.name, all_names),
      all_choices = all_names,
    }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if Fk.all_card_types[self.interaction.data] == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = moxie.name
    return card
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(moxie.name, Player.HistoryPhase) == 0 and
      table.find(player:getPile("mini__wenzhang"), function (id)
        local card = Fk:getCardById(id)
        return card.type == Card.TypeBasic or card:isCommonTrick()
      end)
  end,
})

return moxie
