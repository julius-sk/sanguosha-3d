
local mingdian = fk.CreateSkill{
  name = "mini__mingdian",
}

Fk:loadTranslationTable{
  ["mini__mingdian"] = "名典",
  [":mini__mingdian"] = "准备阶段，你可以展示至多两名角色的各一张手牌并获得之，然后其使用当前手牌中牌名字数不小于此牌的牌无次数限制，"..
  "直到其下个结束阶段。",

  ["#mini__mingdian-choose"] = "名典：展示至多两名角色各一张手牌并获得之",
  ["@@mini__mingdian-inhand"] = "名典",

  ["$mini__mingdian1"] = "",
  ["$mini__mingdian2"] = "",
}

mingdian:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mingdian.name) and player.phase == Player.Start and
      table.find(player.room.alive_players, function(p)
        return not p:isKongcheng()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return not p:isKongcheng()
    end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 2,
      prompt = "#mini__mingdian-choose",
      skill_name = mingdian.name,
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
    local tos = event:getCostData(self).tos or {}
    for _, to in ipairs(tos) do
      if player.dead then return end
      if not to:isKongcheng() then
        local card = room:askToChooseCard(player, {
          target = to,
          flag = "h",
          skill_name = mingdian.name,
        })
        local n = Fk:getCardById(card):getNameLength()
        to:showCards(card)
        if player.dead then return end
        if to ~= player and table.contains(to:getCardIds("h"), card) then
          room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, mingdian.name, nil, true, player)
        end
        for _, id in ipairs(to:getCardIds("h")) do
          if Fk:getCardById(id):getNameLength() >= n then
            room:setCardMark(Fk:getCardById(id), "@@mini__mingdian-inhand", 1)
          end
        end
      end
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(mingdian.name) and player.phase == Player.Finish
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:clearHandMark(player, "@@mini__mingdian-inhand")
  end,
})

mingdian:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    if card and card:getMark("@@mini__mingdian-inhand") > 0 then return true end
  end
})

mingdian:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return player:getMark("mingdian_update") > 0 and
      data.card:getMark("@@mini__mingdian-inhand") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data:setDisresponsive()
  end,
})

return mingdian
