
local zaiqi = fk.CreateSkill {
  name = "wzzz__zaiqi",
}

Fk:loadTranslationTable{
  ["wzzz__zaiqi"] = "再起",
  [":wzzz__zaiqi"] = "弃牌阶段结束时，若你本回合弃置过牌，你可以令至多X名其他角色依次选择一项（X为本回合置入过弃牌堆的红色牌数且至多为3）：" ..
  "1.令你摸一张牌；2.弃置一张牌。",

  ["#wzzz__zaiqi-choose"] = "再起：令至多%arg名其他角色选择：你摸一张牌，或弃置一张牌",
  ["#wzzz__zaiqi-discard"] = "再起：弃置一张牌，或点“取消” %src 摸一张牌",

  ["$wzzz__zaiqi1"] = "山辟路窄，误遭汝手，如何肯服？",
  ["$wzzz__zaiqi2"] = "待我重整兵马，来日一决雌雄！",
}

zaiqi:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(zaiqi.name) and player.phase == Player.Discard and
      #player.room:getOtherPlayers(player, false) > 0 then
      local yes1, yes2
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.moveReason == fk.ReasonDiscard and move.proposer == player then
            yes1 = true
          end
          if move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if info.beforeCard.color == Card.Red then
                yes2 = true
                break
              end
            end
          end
        end
        if yes1 and yes2 then
          return true
        end
      end, Player.HistoryTurn)
      return yes1 and yes2
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard.color == Card.Red then
              n = n + 1
            end
          end
        end
        if n > 2 then
          return true
        end
      end
    end, Player.HistoryTurn)
    n = math.min(n, 3)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = n,
      targets = room:getOtherPlayers(player, false),
      skill_name = zaiqi.name,
      prompt = "#wzzz__zaiqi-choose:::"..n,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if player.dead then return end
      if not p.dead then
        if not p:isNude() and
          #room:askToDiscard(p, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = zaiqi.name,
            prompt = "#wzzz__zaiqi-discard:" .. player.id,
            cancelable = true,
          }) > 0 then
        else
          player:drawCards(1, zaiqi.name)
        end
      end
    end
  end,
})

return zaiqi
