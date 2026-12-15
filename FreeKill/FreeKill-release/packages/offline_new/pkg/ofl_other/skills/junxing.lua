local junxing = fk.CreateSkill {
  name = "ofl__junxing",
}

Fk:loadTranslationTable{
  ["ofl__junxing"] = "峻刑",
  [":ofl__junxing"] = "出牌阶段限一次，你可以弃置任意张手牌并选择一名其他角色，令其选择一项：1.弃置一张与你弃置的牌类别均不同的手牌；"..
  "2.翻面，然后将手牌摸至四张。",

  ["#ofl__junxing"] = "峻刑：弃置任意张手牌，令一名角色选择弃置一张不同类别的手牌或翻面并至四张",
  ["#ofl__junxing-discard"] = "峻刑：你需弃置一张不同类别的手牌，否则翻面并将手牌摸至四张",

  ["$ofl__junxing1"] = "严刑峻法，以破奸诡之胆。",
  ["$ofl__junxing2"] = "你招还是不招？",
}

junxing:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl__junxing",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(junxing.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local types = {"basic", "trick", "equip"}
    for _, id in ipairs(effect.cards) do
      table.removeOne(types, Fk:getCardById(id):getTypeString())
    end
    room:throwCard(effect.cards, junxing.name, player, player)
    if target.dead then return end
    if #types == 0 or #room:askToDiscard(target, {
      skill_name = junxing.name,
      include_equip = false,
      min_num = 1,
      max_num = 1,
      pattern = ".|.|.|hand|.|" .. table.concat(types, ","),
      prompt = "#ofl__junxing-discard",
      cancelable = true,
    }) == 0 then
      target:turnOver()
      if not target.dead and target:getHandcardNum() < 4 then
        target:drawCards(4 - target:getHandcardNum(), junxing.name)
      end
    end
  end,
})

return junxing
