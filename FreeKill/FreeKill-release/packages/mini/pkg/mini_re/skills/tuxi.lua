
local tuxi = fk.CreateSkill({
  name = "mini_mou__tuxi",
})

Fk:loadTranslationTable{
  ["mini_mou__tuxi"] = "突袭",
  [":mini_mou__tuxi"] = "你的回合内限三次，当你不因此技能获得牌后，你可以将其中任意张牌置入弃牌堆，" ..
  "然后你获得至多X名其他角色各一张手牌（X为你此次以此法置入弃牌堆的牌数）。",

  ["#mini_mou__tuxi"] = "突袭：你可以将获得的牌置入弃牌堆，获得至多等量其他角色各一张牌",

  ["$mini_mou__tuxi1"] = "召虎踏风至，誓擒碧眼儿！",
  ["$mini_mou__tuxi2"] = "孙郎射虎？哼，虎吞孙郎！",
}

tuxi:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  times = function (self, player)
    return 3 - player:usedSkillTimes(tuxi.name, Player.HistoryTurn)
  end,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tuxi.name) and
      player.room:getCurrent() == player and
      player:usedSkillTimes(tuxi.name, Player.HistoryTurn) < 3 then
      local ids = {}
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName ~= tuxi.name then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              table.insertIfNeed(ids, info.cardId)
            end
          end
        end
      end
      ids = player.room.logic:moveCardsHoldingAreaCheck(ids)
      if #ids > 0 then
        event:setCostData(self, { cards = ids })
        return true
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mou__tuxi_active",
      prompt = "#mini_mou__tuxi",
      extra_data = { optional_cards = event:getCostData(self).cards }
    })
    if success and dat then
      room:sortByAction(dat.targets)
      event:setCostData(self, { cards = dat.cards, tos = dat.targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tuxi.name
    local room = player.room
    local costData = event:getCostData(self)
    local tos = costData.tos or {}
    room:moveCardTo(costData.cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, skillName, nil, true, player)
    for _, to in ipairs(tos) do
      if player.dead then return end
      if not to:isKongcheng() then
        local cid = room:askToChooseCard(player, {
          target = to,
          flag = "h",
          skill_name = skillName,
        })
        room:obtainCard(player, cid, false, fk.ReasonPrey, player, skillName)
      end
    end
  end,
})

return tuxi
