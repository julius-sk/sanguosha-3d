
local mingzhong = fk.CreateSkill {
  name = "mingzhong",
}

Fk:loadTranslationTable{
  ["mingzhong"] = "明忠",
  [":mingzhong"] = "每轮开始时，将你的随机半数手牌标记为“忠”，将其他角色的随机半数手牌标记为“内”。"..
  "有“忠”于你回合内被使用、打出或弃置后，你选择一项：1.回复1点体力；2.视为使用一张本回合被使用过的基本牌或普通锦囊牌"..
  "（没有角色处于濒死状态方可选择）；有“内”被使用、打出或弃置后，你于结束阶段对该角色造成1点伤害。",

  ["@@mingzhong_loyalist-inhand"] = "忠",
  ["@@mingzhong_renegade-inhand"] = "内",
  ["#mingzhong-use"] = "明忠：视为使用其中一张牌，或点“取消”回复1点体力",

  ["$mingzhong1"] = "我这样的忠臣，你打着灯笼都找不到！",
  ["$mingzhong2"] = "我这种人帅心善能力强的忠臣，家人们谁懂啊？",
}

mingzhong:addEffect(fk.RoundStart, {
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(mingzhong.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = room:tableRandomPick(player:getCardIds("h"), (1 + player:getHandcardNum()) // 2)
    if #cards > 0 then
      for _, id in ipairs(cards) do
        room:setCardMark(Fk:getCardById(id, true), "@@mingzhong_loyalist-inhand", 1)
      end
    end
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      cards = room:tableRandomPick(p:getCardIds("h"), (1 + p:getHandcardNum()) // 2)
      if #cards > 0 then
        for _, id in ipairs(cards) do
          room:setCardMark(Fk:getCardById(id, true), "@@mingzhong_renegade-inhand", 1)
        end
      end
    end
  end,
})

mingzhong:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(mingzhong.name) and player.room:getCurrent() == player then
      for _, move in ipairs(data) do
        if move.from and table.contains({ fk.ReasonUse, fk.ReasonResponse, fk.ReasonDiscard }, move.moveReason) then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard:getMark("@@mingzhong_loyalist-inhand") > 0 then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local names = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      if e.data.card.type == Card.TypeBasic or e.data.card:isCommonTrick() then
        table.insertIfNeed(names, e.data.card.name)
      end
    end, Player.HistoryTurn)
    if #names == 0 or table.find(room:getAlivePlayers(false), function (p)
      return p.dying
    end) then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = mingzhong.name,
      }
      return
    end
    if not room:askToUseVirtualCard(player, {
      name = names,
      skill_name = mingzhong.name,
      prompt = "#mingzhong-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
    }) then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = mingzhong.name,
      }
    end
  end,

  can_refresh = function (self, event, target, player, data)
    if not player.dead then
      for _, move in ipairs(data) do
        if move.from == player and table.contains({ fk.ReasonUse, fk.ReasonResponse, fk.ReasonDiscard }, move.moveReason) then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard:getMark("@@mingzhong_renegade-inhand") > 0 then
              return true
            end
          end
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "mingzhong-turn", 1)
  end,
})

mingzhong:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(mingzhong.name) and target.phase == Player.Finish and
      table.find(player.room:getAlivePlayers(false), function (p)
        return p:getMark("mingzhong-turn") > 0
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(), function (p)
        return p:getMark("mingzhong-turn") > 0
      end)
    for _, p in ipairs(targets) do
      if not p.dead then
        room:doIndicate(player, { p })
        room:damage{
          from = player,
          to = p,
          damage = 1,
          skillName = mingzhong.name,
        }
      end
    end
  end,
})

return mingzhong
