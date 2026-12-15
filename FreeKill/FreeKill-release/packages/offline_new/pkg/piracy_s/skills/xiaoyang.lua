
local xiaoyang = fk.CreateSkill({
  name = "ofl__xiaoyang",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable {
  ["ofl__xiaoyang"] = "枭扬",
  [":ofl__xiaoyang"] = "锁定技，你的出牌阶段：只能使用一张【杀】；你失去一张牌后可以摸一张牌。",
}

xiaoyang:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xiaoyang.name) and player.phase == Player.Play then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xiaoyang.name,
    })
  end,
  on_use = function(self, event, target, player, data)
    local n = 0
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            n = n + 1
          end
        end
      end
    end
    player:drawCards(n, xiaoyang.name)
  end,
})

xiaoyang:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and player.phase == Player.Play
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "ofl__xiaoyang-phase", 1)
  end,
})

xiaoyang:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return player:hasSkill(xiaoyang.name) and player.phase == Player.Play and
      card and card.trueName == "slash" and player:getMark("ofl__xiaoyang-phase") > 0
  end,
})

xiaoyang:addAcquireEffect(function (self, player, is_start, src)
  if player.phase == Player.Play then
    local room = player.room
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      if e.data.from == player and e.data.card.trueName == "slash" then
        room:setPlayerMark(player, "ofl__xiaoyang-phase", 1)
        return true
      end
    end, Player.HistoryPhase)
  end
end)

return xiaoyang
