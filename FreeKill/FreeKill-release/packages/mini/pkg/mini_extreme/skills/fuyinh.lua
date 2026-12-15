local fuyinh = fk.CreateSkill {
  name = "mini__fuyinh",
}

Fk:loadTranslationTable{
  ["mini__fuyinh"] = "覆胤",
  [":mini__fuyinh"] = "游戏开始时，你可以令一名其他角色获得“覆胤”标记。" ..
  "拥有“覆胤”标记的角色跳过其每个回合的首个摸牌阶段。" ..
  "摸牌阶段，你多摸三张牌，然后从摸到的牌中交给有“覆胤”标记的角色X张牌（X为其本轮摸牌阶段基础摸牌数）。",

  ["#mini__fuyinh-choose"] = "覆胤：你可以令一名角色获得“覆胤”标记！",
  ["@@mini__fuyinh"] = "覆胤",
  ["#mini__fuyinh-give"] = "覆胤：请交给“覆胤”角色%arg张牌",

  ["$mini__fuyinh1"] = "覆掌播云雨，天日亦可移。",
  ["$mini__fuyinh2"] = "云雾笼寒水，烟霞蔽重霄。",
}

fuyinh:addEffect(fk.GameStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fuyinh.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#mini__fuyinh-choose",
      skill_name = fuyinh.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(to, "@@mini__fuyinh", 1)
  end,
})

fuyinh:addEffect(fk.EventPhaseChanging, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and data.phase == Player.Draw and
      not data.skipped and player:getMark("@@mini__fuyinh") > 0 and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_use = function (self, event, target, player, data)
    data.skipped = true
  end,
})

fuyinh:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuyinh.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data.n = data.n + 3
  end,
})

fuyinh:addEffect(fk.AfterDrawNCards, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuyinh.name, true) and
      not player:isKongcheng() and data.n > 0 and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:getMark("@@mini__fuyinh") > 0
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:getMark("@@mini__fuyinh") > 0
    end)
    local ids = {}
    room.logic:getEventsByRule(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.to == player and move.skillName == "phase_draw" then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              table.insertIfNeed(ids, info.cardId)
            end
          end
          return true
        end
      end
    end, nil, Player.HistoryPhase)
    if #ids == 0 then return end
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      targets = targets,
      skill_name = fuyinh.name,
      min_num = 1,
      max_num = 1,
      min_card_num = 2,
      max_card_num = 2,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#mini__fuyinh-give:::2",
      cancelable = false,
    })
    room:obtainCard(to[1], cards, false, fk.ReasonGive, player, fuyinh.name)
  end,
})

return fuyinh
