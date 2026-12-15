local jiaozhao_viewas = fk.CreateSkill{
  name = "m_ex__jiaozhao&",
}

Fk:loadTranslationTable {
  ["m_ex__jiaozhao&"] = "矫诏",
  [":m_ex__jiaozhao&"] = "你可以将“矫诏”牌当声明的牌使用（不能对你或本轮已成为过“矫诏”牌目标的角色使用）。",
}

jiaozhao_viewas:addEffect("viewas", {
  pattern = ".",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  prompt = function(self, player, selected_cards)
    return "#m_ex__jiaozhao-viewas:::" .. player:getMark("@m_ex__jiaozhao")
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select, true):getMark("@@m_ex__jiaozhao-inhand") ~= 0
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local name = player:getMark("@m_ex__jiaozhao")
    if name ~= 0 and Fk.all_card_types[name] then
      return Fk:cloneCard(name, nil, nil, "m_ex__jiaozhao", cards)
    end
  end,
  enabled_at_play = function(self, player)
    local name = player:getMark("@m_ex__jiaozhao")
    return name ~= 0 and Fk.all_card_types[name] and not Fk.all_card_types[name].is_passive
  end,
  enabled_at_response = function(self, player, response)
    if not response then
      local name = player:getMark("@m_ex__jiaozhao")
      return name ~= 0 and Exppattern:Parse(Fk.currentResponsePattern):matchExp(name)
    end
  end,
  enabled_at_nullification = function(self, player, data)
    return player:getMark("@m_ex__jiaozhao") == "nullification"
  end,
})

jiaozhao_viewas:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local ret, benefit = nil, 0
    for _, id in ipairs(ai:getEnabledCards()) do
      local card = Fk:getCardById(id)
      if card then
        ai:selectSkill(self.skill_name, true)
        ai:selectCard(id, true)
        for targets in self:searchTargetSelections(ai) do
          local tmp = ai:getBenefitOfEvents(function(logic)
            logic:useCard{
              from = ai.player,
              tos = targets or card:getDefaultTarget(ai.player),
              card = card,
            }
          end)
          if tmp > benefit then
            ret, benefit = { { id }, targets or {} }, tmp
          end
        end
        ai:unSelectAll()
      end
    end
    if ret then
      return ret, benefit
    end
  end,
})

return jiaozhao_viewas
