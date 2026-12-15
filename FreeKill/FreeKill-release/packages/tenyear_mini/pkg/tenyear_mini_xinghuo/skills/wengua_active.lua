
local wengua_active = fk.CreateSkill {
  name = "ty_m__wengua&",
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      if to ~= player then
        ret[tostring(to.id)] = {
          [Player.HistoryPhase] = 1,
        }
      end
    end
    return ret
  end,
}

Fk:loadTranslationTable{
  ["ty_m__wengua&"] = "问卦",
  [":ty_m__wengua&"] = "出牌阶段限一次，你可以交给徐氏一张牌，然后其可以将此牌置于牌堆顶或牌堆底，其与你从另一端摸一张牌。",
}

wengua_active:addEffect("active", {
  mute = true,
  prompt = "#wengua&",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function (p)
      return p ~= player and p:hasSkill("ty_m__wengua") and
        wengua_active:withinBranchTimesLimit(player, tostring(p.id), Player.HistoryPhase)
    end)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:hasSkill("ty_m__wengua") and
      wengua_active:withinBranchTimesLimit(player, tostring(to_select.id), Player.HistoryPhase)
  end,
  history_branch = function(self, player, data)
    return tostring(data.tos[1].id)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:notifySkillInvoked(target, "ty_m__wengua", "support")
    target:broadcastSkillInvoke("ty_m__wengua")
    target:addSkillUseHistory("ty_m__wengua", 1)
    local id = effect.cards[1]
    room:obtainCard(target, id, false, fk.ReasonGive, player)
    if target.dead or not table.contains(target:getCardIds("h"), id) then return end
    local choices = { "Top", "Bottom" }
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = "wengua",
      prompt = "#wengua-choice::"..player.id..":"..Fk:getCardById(id):toLogString(),
      cancelable = true,
    })
    if choice == "Cancel" then return end
    local index = 1
    if choice == "Bottom" then
      index = -1
    end
    room:moveCards({
      ids = effect.cards,
      from = target,
      toArea = Card.DrawPile,
      moveReason = fk.ReasonJustMove,
      skillName = "wengua",
      drawPilePosition = index,
    })
    if choice == "Top" then
      if not player.dead then
        player:drawCards(1, "ty_m__wengua", "bottom")
      end
      if not target.dead then
        target:drawCards(1, "ty_m__wengua", "bottom")
      end
    else
      if not player.dead then
        player:drawCards(1, "ty_m__wengua")
      end
      if not target.dead then
        target:drawCards(1, "ty_m__wengua")
      end
    end
  end,
})

return wengua_active
