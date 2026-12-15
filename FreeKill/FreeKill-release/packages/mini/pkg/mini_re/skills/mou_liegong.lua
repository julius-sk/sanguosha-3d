local mouLiegong = fk.CreateSkill {
  name = "mini_mou__liegong",
}

Fk:loadTranslationTable {
  ["mini_mou__liegong"] = "烈弓",
  [":mini_mou__liegong"] = "你使用或打出牌时或成为其他角色使用牌的目标后，若此牌的花色未被“烈弓”记录，"
      .. "则记录此种花色。当你使用【杀】指定唯一目标后，你可以亮出牌堆顶的X张牌"
      .. "（X为你记录的花色数-1，且至少为0），然后每有一张牌花色与“烈弓”记录的"
      .. "花色相同，你令此【杀】伤害+1，且其不能使用“烈弓”记录花色的牌响应此"
      .. "【杀】。若如此做，此【杀】结算结束后，清除“烈弓”记录的花色。"
      .. "出牌阶段限一次，你可以将所有与“烈弓”记录的花色相同的手牌当作无次数限制的【杀】使用，然后你摸等于此【杀】造成过的伤害值张牌（至多四张）。",

  ["@mini_mouliegongRecord"] = "烈弓",
  ["#mini_mou__liegong_filter"] = "烈弓",
  ["#mini_mou__liegong-invoke"] = "对 %src 发动“烈弓”：其不能使用你记录花色的【闪】，且可能加伤",

  ["$mini_mou__liegong1"] = "还有哪个愿饮我锋矢？",
  ["$mini_mou__liegong2"] = "老夫张弓一射，便叫敌军立毙一将！",
}

mouLiegong:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  filter_pattern = function(self, player, card_name)
    local cards = player:getCardIds("h")
    local suits = player:getMark("@mini_mouliegongRecord")
    local c = table.filter(cards, function(id) return table.contains(suits, Fk:getCardById(id):getSuitString(true)) end)
    return {
      max_num = #c,
      min_num = #c,
      pattern = ".|.|" .. table.concat(suits, ",") .. "|hand",
      subcards = c,
    }
  end,
  card_filter = Util.FalseFunc,
  enabled_at_play = function(self, player)
    if player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and
        not player:isKongcheng() and player:getMark("@mini_mouliegongRecord") ~= 0 then
      local cards = player:getCardIds("h")
      local suits = player:getMark("@mini_mouliegongRecord")
      return not not table.find(cards, function(id)
        return table.contains(suits, Fk:getCardById(id):getSuitString(true))
      end)
    end
  end,
  enabled_at_response = Util.FalseFunc,
  view_as = function(self, player, cards)
    cards = player:getCardIds("h")
    local suits = player:getMark("@mini_mouliegongRecord")
    cards = table.filter(cards, function(id) return table.contains(suits, Fk:getCardById(id):getSuitString(true)) end)
    return Fk:cloneCard("slash", nil, nil, mouLiegong.name, cards)
  end,
  after_use = function(self, player, use)
    if not player:isAlive() then return end
    local damage = use.damageDealt
    if not damage then return end
    local n = 0
    for _, v in pairs(damage) do
      n = n + v
    end
    if n > 0 then
      player:drawCards(math.min(4, n), mouLiegong.name)
    end
  end,
})

mouLiegong:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return
        target == player and
        player:hasSkill(mouLiegong.name) and
        data.card.trueName == "slash" and
        data:isOnlyTarget(data.to) and
        player:getMark("@mini_mouliegongRecord") ~= 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player,
      { skill_name = mouLiegong.name, prompt = "#mini_mou__liegong-invoke:" .. data.to.id })
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = mouLiegong.name
    local room = player.room

    -- 让他不能出闪
    local suits = player:getMark("@mini_mouliegongRecord")
    data.extra_data = data.extra_data or {}
    data.extra_data.mini_mou__liegong_suits = data.extra_data.mini_mou__liegong_suits or {}
    data.extra_data.mini_mou__liegong_suits[data.to.id] = suits

    -- 展示牌堆顶的牌，计算加伤数量
    if #suits > 1 then
      local cards = room:getNCards(#suits - 1)
      room:moveCardTo(cards, Card.Processing, nil, fk.ReasonJustMove, skillName, nil, true, player)
      data.additionalDamage = data.additionalDamage or 0
      for _, id in ipairs(cards) do
        if table.contains(suits, Fk:getCardById(id):getSuitString(true)) then
          room:setCardEmotion(id, "judgegood")
          data.additionalDamage = data.additionalDamage + 1
        else
          room:setCardEmotion(id, "judgebad")
        end
        room:delay(200)
      end
      room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, skillName)
    end
  end,
})

---@type TrigSkelSpec<UseCardFunc | RespondCardFunc | AimFunc>
local liegong_spec = {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(mouLiegong.name) and data.card.suit ~= Card.NoSuit
  end,
  on_refresh = function(self, event, target, player, data)
    local suit = data.card:getSuitString(true)
    local record = player:getTableMark("@mini_mouliegongRecord")
    if table.insertIfNeed(record, suit) then
      player.room:setPlayerMark(player, "@mini_mouliegongRecord", record)
    end
  end
}

mouLiegong:addEffect(fk.TargetConfirmed, {
  can_refresh = liegong_spec.can_refresh,
  on_refresh = liegong_spec.on_refresh,
})

mouLiegong:addEffect(fk.CardUsing, {
  can_refresh = liegong_spec.can_refresh,
  on_refresh = liegong_spec.on_refresh,
})

mouLiegong:addEffect(fk.CardResponding, {
  can_refresh = liegong_spec.can_refresh,
  on_refresh = liegong_spec.on_refresh,
})

mouLiegong:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.mini_mou__liegong_suits
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@mini_mouliegongRecord", 0)
  end,
})

mouLiegong:addEffect(fk.HandleAskForPlayCard, {
  can_refresh = function(self, event, target, player, data)
    if data.eventData and data.eventData.to == player then
      local dat = data.eventData.extra_data
      return dat and dat.mini_mou__liegong_suits and dat.mini_mou__liegong_suits[player.id]
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if not data.afterRequest then
      room:setBanner("mini_mou__liegong_suits", data.eventData.extra_data.mini_mou__liegong_suits[player.id])
    else
      room:setBanner("mini_mou__liegong_suits", nil)
    end
  end,
})

mouLiegong:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    local suits = Fk:currentRoom():getBanner("mini_mou__liegong_suits")
    if suits then
      return card.name == "jink" and table.contains(suits, card:getSuitString(true))
    end
  end,
})

mouLiegong:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return player and card and table.contains(card.skillNames, "mini_mou__liegong")
  end
})

mouLiegong:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@mini_mouliegongRecord", 0)
end)

return mouLiegong
