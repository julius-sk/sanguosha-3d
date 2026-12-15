local dimeng = fk.CreateSkill {
  name = "ofl_ex__dimeng",
}

Fk:loadTranslationTable{
  ["ofl_ex__dimeng"] = "缔盟",
  [":ofl_ex__dimeng"] = "出牌阶段限一次，你可以选择两名手牌数相差小于3的其他角色，这些角色分别可以使用至多三张手牌，然后交换双方手牌。",

  ["#ofl_ex__dimeng-active"] = "缔盟：你可选择两名手牌数相差小于3的其他角色，其可分别使用手牌，然后交换手牌",
  ["#ofl_ex__dimeng-use"] = "缔盟：你可以使用一张手牌（共可依次使用%arg张）",
}

dimeng:addEffect("active", {
  prompt = "#ofl_ex__dimeng-active",
  card_num = 0,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(dimeng.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if to_select == player then
      return false
    end

    if #selected == 1 then
      return math.abs(to_select:getHandcardNum() - selected[1]:getHandcardNum()) < 3
    elseif #selected == 0 then
      return true
    end
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = dimeng.name
    local tos = effect.tos

    room:sortByAction(tos)
    for _, p in ipairs(tos) do
      for i = 1, 3 do
        local use = room:askToUseRealCard(
          p,
          {
            pattern = ".|.|.|hand",
            skill_name = skillName,
            prompt = "#ofl_ex__dimeng-use:::" .. (4 - i),
          }
        )

        if not use then
          break
        end
      end
    end

    room:swapAllCards(effect.from, effect.tos, skillName)
  end,
})

return dimeng
