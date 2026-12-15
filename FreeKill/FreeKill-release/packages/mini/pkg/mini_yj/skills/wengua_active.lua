local wengua_active = fk.CreateSkill {
  name = "mini__wengua&"
}

Fk:loadTranslationTable{
  ["mini__wengua&"] = "问卦",
  [":mini__wengua&"] = "出牌阶段限一次，你可以交给徐氏一张牌，然后其可以将此牌置于牌堆顶或牌堆底，其与你从另一端摸一张牌。",

  ["#mini__wengua&"] = "问卦：交给徐氏一张牌，其可以将此牌置于牌堆顶或牌堆底，你与其从另一端各摸一张牌",
  ["#mini__wengua-choice"] = "问卦：你可以将 %arg 置于牌堆顶或牌堆底，然后你与 %dest 从另一端摸一张牌",
  ["#mini__wengua-ask"] = "选择“问卦”交牌的对象",
}

wengua_active:addEffect("active", {
  anim_type = "support",
  prompt = "#mini__wengua&",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function(p)
      return p ~= player and p:hasSkill("mini__wengua", true) and
        player:usedSkillTimes(wengua_active.name, Player.HistoryPhase, tostring(p.id)) == 0
    end)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  target_filter = Util.FalseFunc,
  on_cost = function (self, player, data)
    local targets = table.filter(Fk:currentRoom().alive_players, function(p)
      return p ~= player and p:hasSkill("mini__wengua", true) and
        player:usedSkillTimes(wengua_active.name, Player.HistoryPhase, tostring(p.id)) == 0
    end)
    if #targets == 0 then
      return {}
    elseif #targets == 1 then
      data.tos = targets
      return {history_branch = tostring(targets[1].id)}
    else
      local room = player.room
      local target = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        skill_name = "mini__wengua",
        prompt = "#mini__wengua-ask",
        cancelable = false,
      })
      data.tos = target
      return {history_branch = tostring(target[1].id)}
    end
  end,
  on_use = function(self, room, effect)
    if #effect.tos == 0 then return end
    local player = effect.from
    local target = effect.tos[1]
    target:broadcastSkillInvoke("mini__wengua")
    target:addSkillUseHistory("mini__wengua", 1)
    local id = effect.cards[1]
    room:obtainCard(target, id, false, fk.ReasonGive, player)
    if target.dead or not table.contains(target:getCardIds("h"), id) then return end
    local choices = {"Top", "Bottom", "Cancel"}
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = "mini__wengua",
      prompt = "#mini__wengua-choice::"..player.id..":"..Fk:getCardById(id):toLogString(),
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
      skillName = "mini__wengua",
      drawPilePosition = index,
    })
    if choice == "Top" then
      if not player.dead then
        player:drawCards(1, "mini__wengua", "bottom")
      end
      if not target.dead then
        target:drawCards(1, "mini__wengua", "bottom")
      end
    else
      if not player.dead then
        player:drawCards(1, "mini__wengua")
      end
      if not target.dead then
        target:drawCards(1, "mini__wengua")
      end
    end
  end,
})

return wengua_active
