
local xiemu_active = fk.CreateSkill {
  name = "wzzz__xiemu&",
}

Fk:loadTranslationTable{
  ["wzzz__xiemu&"] = "协穆",
  [":wzzz__xiemu&"] = "出牌阶段限一次，你可以交给马良一张基本牌并展示之，然后其可以令你本回合攻击范围+1。",

  ["#wzzz__xiemu&"] = "协穆：交给马良一张基本牌，其可以令你本回合攻击范围+1",
}

xiemu_active:addEffect("active", {
  mute = true,
  card_num = 1,
  target_num = 1,
  prompt = "#wzzz__xiemu&",
  can_use = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function (p)
      return p ~= player and p:hasSkill("wzzz__xiemu") and p:usedSkillTimes("wzzz__xiemu", Player.HistoryPhase) == 0
    end)
  end,
  card_filter = function (self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeBasic
  end,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and to_select:hasSkill("wzzz__xiemu") and to_select:usedSkillTimes("wzzz__xiemu", Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:notifySkillInvoked(target, "wzzz__xiemu", "support")
    target:broadcastSkillInvoke("wzzz__xiemu")
    target:addSkillUseHistory("wzzz__xiemu", 1)
    room:moveCardTo(effect.cards, Card.PlayerHand, target, fk.ReasonGive, "wzzz__xiemu", nil, true, player)
    if target.dead or not table.contains(target:getCardIds("h"), effect.cards[1]) then return end
    player:showCards(effect.cards)
    if player.dead or target.dead then return end
    if room:askToSkillInvoke(target, {
      skill_name = "wzzz__xiemu",
      prompt = "#wzzz__xiemu-ask::"..player.id,
    }) then
      room:addPlayerMark(player, "wzzz__xiemu-turn", 1)
    end
  end,
})

return xiemu_active
