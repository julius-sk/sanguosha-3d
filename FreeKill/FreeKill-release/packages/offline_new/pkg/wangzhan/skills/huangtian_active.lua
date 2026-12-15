
local huangtian_active = fk.CreateSkill {
  name = "wzzz__huangtian_active&",
}

Fk:loadTranslationTable{
  ["wzzz__huangtian_active&"] = "黄天",
  [":wzzz__huangtian_active&"] = "出牌阶段限一次，你可以交给张角一张【闪】或【闪电】或♠手牌并展示之。",

  ["#wzzz__huangtian"] = "黄天：选择一张【闪】【闪电】或♠手牌交给一名拥有“黄天”的角色",
}

huangtian_active:addEffect("active", {
  anim_type = "support",
  prompt = "#wzzz__huangtian",
  mute = true,
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    if player:usedSkillTimes(huangtian_active.name, Player.HistoryPhase) < 1 and player.kingdom == "qun" then
      return table.find(Fk:currentRoom().alive_players, function(p)
        return p:hasSkill("wzzz__huangtian") and p ~= player
      end)
    end
    return false
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < 1 and
      (Fk:getCardById(to_select).name == "jink" or Fk:getCardById(to_select).name == "lightning" or
      Fk:getCardById(to_select).suit == Card.Spade) and
      table.contains(player:getCardIds("h"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.filter(room.alive_players, function(p)
      return p:hasSkill("wzzz__huangtian") and p ~= player
    end)
    local target
    if #targets == 1 then
      target = targets[1]
    else
      target = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = "wzzz__huangtian",
        prompt = "#wzzz__huangtian",
        cancelable = false,
      })[1]
    end
    if not target then return end
    room:notifySkillInvoked(target, "wzzz__huangtian")
    target:broadcastSkillInvoke("wzzz__huangtian")
    room:moveCardTo(effect.cards, Player.Hand, target, fk.ReasonGive, "wzzz__huangtian", nil, true, player)
  end,
})

return huangtian_active
