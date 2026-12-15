
local xunxiang = fk.CreateSkill {
  name = "xunxiang",
  max_branches_use_time = {
    ["spade"] = {
      [Player.HistoryTurn] = 1
    },
    ["heart"] = {
      [Player.HistoryTurn] = 1
    },
    ["club"] = {
      [Player.HistoryTurn] = 1
    },
    ["diamond"] = {
      [Player.HistoryTurn] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["xunxiang"] = "寻香",
  [":xunxiang"] = "每回合每种花色各限一次，你使用或打出牌结算后，你可以观看牌堆顶四张牌，并获得与使用或打出牌相同花色牌。"..
  "每回合你使用或打出过的牌花色数达到2时，此技能观看牌数+1（至多+3）。",

  ["#xunxiang-invoke"] = "寻香：观看牌堆顶的%arg张牌，获得其中的所有%arg2牌",

  ["$xunxiang1"] = "提篮寻百味，晚来作汤羹。",
  ["$xunxiang2"] = "小锄刨玉节，巧炙易牙惊。",
}

local spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return data.from == player and player:hasSkill(xunxiang.name) and
      xunxiang:withinBranchTimesLimit(player, data.card:getSuitString(), Player.HistoryTurn)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = xunxiang.name,
      prompt = "#xunxiang-invoke:::"..(4 + player:getMark(xunxiang.name))..":"..data.card:getSuitString()
    }) then
      event:setCostData(self, { history_branch = data.card:getSuitString() })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:getNCards(4 + player:getMark(xunxiang.name))
    room:viewCards(player, {
      cards = cards,
      skill_name = xunxiang.name,
    })
    local suit = data.card.suit
    cards = table.filter(cards, function(id)
      return Fk:getCardById(id).suit == suit
    end)
    if #cards > 0 then
      room:obtainCard(player, cards, false, fk.ReasonJustMove, player, xunxiang.name)
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(xunxiang.name, true) and
      player:getMark(xunxiang.name) < 3 and #player:getTableMark("xunxiang-turn") < 2 and
      data.card.suit ~= Card.NoSuit
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "xunxiang-turn", data.card.suit)
    if #player:getTableMark("xunxiang-turn") >= 2 then
      room:addPlayerMark(player, xunxiang.name, 1)
    end
  end,
}
xunxiang:addEffect(fk.CardUseFinished, spec)
xunxiang:addEffect(fk.CardRespondFinished, spec)

xunxiang:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, xunxiang.name, 0)
end)

xunxiang:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return xunxiang
