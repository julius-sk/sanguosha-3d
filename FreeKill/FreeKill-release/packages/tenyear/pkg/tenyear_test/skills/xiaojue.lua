
local xiaojue = fk.CreateSkill {
  name = "xiaojue",
}

Fk:loadTranslationTable{
  ["xiaojue"] = "骁决",
  [":xiaojue"] = "出牌阶段限两次，你可以视为使用一张【决斗】。你使用【决斗】指定唯一目标后，你可以重铸你与目标角色相同数量的任意张牌，"..
  "且你与其各只能使用或打出因此重铸获得的牌直到本回合结束。",

  ["#xiaojue"] = "骁决：你可以视为使用一张【决斗】",
  ["#xiaojue-invoke"] = "骁决：你可以重铸你和 %dest 等量张牌，双方本回合只能使用打出因此获得的牌",
  ["#xiaojue-recast"] = "骁决：重铸双方等量张牌",
  ["@@xiaojue-inhand-turn"] = "骁决",

  ["$xiaojue1"] = "",
  ["$xiaojue2"] = "",
}

xiaojue:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#xiaojue",
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    return Fk:cloneCard("duel", nil, nil, xiaojue.name)
  end,
  enabled_at_play = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) < 2
  end,
})

Fk:addPoxiMethod{
  name = xiaojue.name,
  prompt = "#xiaojue-recast",
  card_filter = Util.TrueFunc,
  feasible = function (selected, data, extra_data)
    if #selected > 0 and #selected % 2 == 0 then
      local n = 0
      for _, id in ipairs(selected) do
        if Fk:currentRoom():getCardOwner(id) == Self then
          n = n + 1
        end
      end
      return n == #selected / 2
    end
  end,
}

xiaojue:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiaojue.name) and
      data.card.trueName == "duel" and data:isOnlyTarget(data.to) and
      not player:isNude() and not data.to:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = xiaojue.name,
      prompt = "#xiaojue-invoke::"..data.to.id
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card_data, extra_data, visible_data = {}, {}, {}
    if not target:isKongcheng() then
      table.insert(card_data, { data.to:toLogString(), data.to:getCardIds("h") })
      for _, id in ipairs(data.to:getCardIds("h")) do
        if not player:cardVisible(id) then
          visible_data[tostring(id)] = false
        end
      end
      if next(visible_data) == nil then visible_data = nil end
      extra_data.visible_data = visible_data
    end
    if #data.to:getCardIds("e") > 0 then
      table.insert(card_data, { data.to:toLogString(), data.to:getCardIds("e") })
    end
    if not player:isKongcheng() then
      table.insert(card_data, { player:toLogString(), player:getCardIds("h") })
    end
    if #player:getCardIds("e") > 0 then
      table.insert(card_data, { player:toLogString(), player:getCardIds("e") })
    end
    local result = room:askToPoxi(player, {
      poxi_type = xiaojue.name,
      data = card_data,
      cancelable = false,
      extra_data = extra_data,
    })
    room:setPlayerMark(player, "xiaojue-turn", 1)
    room:setPlayerMark(data.to, "xiaojue-turn", 1)
    local cards1 = table.filter(result, function(id)
      return table.contains(player:getCardIds("he"), id)
    end)
    room:recastCard(cards1, player, xiaojue.name, "@@xiaojue-inhand-turn")
    local cards2 = table.filter(result, function(id)
      return table.contains(data.to:getCardIds("he"), id)
    end)
    room:recastCard(cards2, data.to, xiaojue.name, "@@xiaojue-inhand-turn")
  end,
})

xiaojue:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player:getMark("xiaojue-turn") > 0 then
      return table.find(Card:getIdList(card), function (id)
        return Fk:getCardById(id):getMark("@@xiaojue-inhand-turn") == 0 and
          Fk:getCardById(id):getMark("@@duyong-inhand") == 0
      end)
    end
  end,
  prohibit_response = function (self, player, card)
    if player:getMark("xiaojue-turn") > 0 then
      return table.find(Card:getIdList(card), function (id)
        return Fk:getCardById(id):getMark("@@xiaojue-inhand-turn") == 0 and
          Fk:getCardById(id):getMark("@@duyong-inhand") == 0
      end)
    end
  end,
})

return xiaojue
