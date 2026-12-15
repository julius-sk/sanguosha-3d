
local zuilun = fk.CreateSkill {
  name = "ofl_ex__zuilun",
}

Fk:loadTranslationTable{
  ["ofl_ex__zuilun"] = "罪论",
  [":ofl_ex__zuilun"] = "准备阶段，你可以摸三张牌；"..
  "结束阶段，你于回合内每有一项未满足，则将一张手牌置于牌堆顶：1.造成过伤害；2.未弃置过牌；3.手牌数为全场最少。"..
  "若均不满足，则你与一名其他角色失去1点体力。",

  ["#ofl_ex__zuilun-invoke"] = "罪论：你可以摸三张牌",
  ["#ofl_ex__zuilun-arrange"] = "罪论：请将%arg张手牌置于牌堆顶",
}

zuilun:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zuilun.name) and player.phase == Player.Start
  end,
  on_cost = function (self,event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zuilun.name,
      prompt = "#ofl_ex__zuilun-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
      player:drawCards(3, zuilun.name)
  end,
})

zuilun:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(zuilun.name) and player.phase == Player.Finish then
      local n = 0
      if #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player
      end, Player.HistoryTurn) > 0 then
        n = n + 1
      end
      if #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard and
            table.find(move.moveInfo, function (info)
              return info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip
            end) then
            return true
          end
        end
      end, Player.HistoryTurn) == 0 then
        n = n + 1
      end
      if table.every(player.room:getAlivePlayers(false), function(p)
        return p:getHandcardNum() >= player:getHandcardNum()
      end) then
        n = n + 1
      end
      if n < 3 then
        event:setSkillData(self, "choice", 3 - n)
        return true
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getSkillData(self, "choice")
    if not player:isKongcheng() then
      local num = math.min(player:getHandcardNum(), n)
      local cards = player:getCardIds("h")
      local result = room:askToGuanxing(player, {
        cards = cards,
        area_names = { "$Hand", "Top" },
        bottom_limit = { num, num },
        skill_name = zuilun.name,
        skip = true,
        prompt = "#ofl_ex__zuilun-arrange:::" .. num,
      })
      if #result.bottom > 0 then
        room:moveCardTo(table.reverse(result.bottom), Card.DrawPile, nil, fk.ReasonJustMove, zuilun.name, nil, false, player)
        if player.dead then return end
      end
    end
    if n == 3 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = zuilun.name,
        prompt = "#zuilun-choose",
        cancelable = false,
      })[1]
      room:loseHp(player, 1, zuilun.name)
      if not to.dead then
        room:loseHp(to, 1, zuilun.name)
      end
    end
  end,
})

return zuilun
