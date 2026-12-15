
local zhengui = fk.CreateSkill {
  name = "ofl_evil__zhengui",
}

Fk:loadTranslationTable{
  ["ofl_evil__zhengui"] = "镇诡",
  [":ofl_evil__zhengui"] = "出牌阶段限一次，你可以弃置一张手牌并选择一名其他角色，该角色需弃置一张与这张牌类别相同的手牌，"..
  "否则其摸一张牌并翻面。",

  ["#ofl_evil__zhengui"] = "镇诡：弃置一张手牌，令一名角色选择弃置一张同类别手牌，或摸一张牌并翻面",
  ["#ofl_evil__zhengui-discard"] = "镇诡：弃置一张%arg手牌，否则摸一张牌并翻面",
}

zhengui:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl_evil__zhengui",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zhengui.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local type = Fk:getCardById(effect.cards[1]):getTypeString()
    room:throwCard(effect.cards, zhengui.name, player, player)
    if target.dead then return end
    if #room:askToDiscard(target, {
      skill_name = zhengui.name,
      include_equip = false,
      min_num = 1,
      max_num = 1,
      pattern = ".|.|.|hand|.|" .. type,
      prompt = "#ofl_evil__zhengui-discard:::"..type,
      cancelable = true,
    }) == 0 then
      target:drawCards(1, zhengui.name)
      if not target.dead then
        target:turnOver()
      end
    end
  end,
})

return zhengui
