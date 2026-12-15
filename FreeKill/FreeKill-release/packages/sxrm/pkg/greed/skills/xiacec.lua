
local xiacec = fk.CreateSkill{
  name = "xiacec",
}

Fk:loadTranslationTable{
  ["xiacec"] = "狭策",
  [":xiacec"] = "准备阶段，你可以令一名角色于其下个出牌阶段仅能使用一张手牌，且此牌额外结算两次。",

  ["#xiacec-choose"] = "狭策：指定一名角色，其下个出牌阶段仅能使用一张手牌且额外结算两次",
  ["@@xiacec-phase"] = "狭策",
}

xiacec:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(xiacec.name) and player.phase == Player.Start
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getAlivePlayers(false),
      skill_name = xiacec.name,
      prompt = "#xiacec-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addPlayerMark(to, xiacec.name, 1)
  end,

  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and
      player:getMark(xiacec.name) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@xiacec-phase", player:getMark(xiacec.name))
    room:setPlayerMark(player, xiacec.name, 0)
  end,
})

xiacec:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and
      player:getMark("@@xiacec-phase") > 0 and
      player:getMark("xiacec_prohibit-phase") == 0 and
      table.find(Card:getIdList(data.card), function (id)
        return table.contains(player:getCardIds("h"), id)
      end)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "xiacec_prohibit-phase", 1)
    data.additionalEffect = (data.additionalEffect or 0) + 2 * player:getMark("@@xiacec-phase")
  end,
})

xiacec:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return player:getMark("@@xiacec-phase") > 0 and
      player:getMark("xiacec_prohibit-phase") > 0 and card and
      table.find(Card:getIdList(card), function (id)
        return table.contains(player:getCardIds("h"), id)
      end)
  end,
})

return xiacec
