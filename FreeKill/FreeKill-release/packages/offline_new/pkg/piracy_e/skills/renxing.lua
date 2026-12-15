
local renxing = fk.CreateSkill {
  name = "ofl_shi__renxing",
}

Fk:loadTranslationTable{
  ["ofl_shi__renxing"] = "任行",
  [":ofl_shi__renxing"] = "每回合首次有牌被弃置后，你可以选择一项：1.将体力回复至上限，并弃置所有手牌；2.与当前回合角色各摸一张牌。",

  ["#ofl_shi__renxing-invoke"] = "任行：你可以选择一项",
  ["ofl_shi__renxing_recover"] = "将体力回复至上限，弃置所有手牌",
  ["ofl_shi__renxing_draw"] = "与%dest各摸一张牌",

  ["$ofl_shi__renxing1"] = "吾乃天子近臣，自依圣命行事。",
  ["$ofl_shi__renxing2"] = "陛下金口玉言，岂会有误？",
}

renxing:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(renxing.name) and player.room:getCurrent() then
      local room = player.room
      local eventId = player:getMark("ofl_shi__renxing-turn")
      if eventId == 0 then
        room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
          if table.find(e.data, function(move)
            return move.moveReason == fk.ReasonDiscard
          end) then
            eventId = e.id
            room:setPlayerMark(player, "ofl_shi__renxing-turn", eventId)
            return true
          end
        end, Player.HistoryTurn)
      end
      return eventId == room.logic:getCurrentEvent().id
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = {}
    if player:isWounded() or not player:isKongcheng() then
      table.insert(choices, "ofl_shi__renxing_recover")
    end
    local current = room:getCurrent()
    if current and not current.dead then
      table.insert(choices, "ofl_shi__renxing_draw::"..current.id)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = renxing.name,
      prompt = "#ofl_shi__renxing-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "ofl_shi__renxing_recover" then
      if player:isWounded() then
        room:recover{
          who = player,
          num = player.maxHp - player.hp,
          recoverBy = player,
          skillName = renxing.name,
        }
      end
      if not player:isKongcheng() then
        player:throwAllCards("h", renxing.name)
      end
    else
      player:drawCards(1, renxing.name)
      if room:getCurrent() and not room:getCurrent().dead then
        room:getCurrent():drawCards(1, renxing.name)
      end
    end
  end,
})

return renxing
