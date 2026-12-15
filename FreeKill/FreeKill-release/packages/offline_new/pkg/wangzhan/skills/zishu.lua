
local zishu = fk.CreateSkill {
  name = "wzzz__zishu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__zishu"] = "自书",
  [":wzzz__zishu"] = "锁定技，当你于回合内不因此法而获得牌后，你摸一张牌；"..
  "其他角色的回合结束后，你弃置X张牌（X为你本回合获得的牌数）。",

  ["$wzzz__zishu1"] = "这一手就看我的吧。",
  ["$wzzz__zishu2"] = "这些牌很好，可是我偏不喜欢。",
}

zishu:addEffect(fk.TurnEnd, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zishu.name) and target ~= player and not player:isNude() and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.to == player and move.toArea == Card.PlayerHand then
            return true
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          n = n + #move.moveInfo
        end
      end
    end, Player.HistoryTurn)
    room:askToDiscard(player, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = zishu.name,
      cancelable = false,
    })
  end,
})

zishu:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zishu.name) and player.room:getCurrent() == player then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand and move.skillName ~= zishu.name then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, zishu.name)
  end,
})

return zishu
