
local qiangwu = fk.CreateSkill {
  name = "mobile__qiangwu",
}

Fk:loadTranslationTable{
  ["mobile__qiangwu"] = "枪舞",
  [":mobile__qiangwu"] = "出牌阶段限一次，你可以弃置一张手牌或牌堆顶的一张牌，然后直到此阶段结束："..
  "1.你使用点数小于等于弃置牌的【杀】无距离限制且不可被响应；2.你使用点数大于等于弃置牌的【杀】无次数限制且不计入次数。"..
  "乘势：此【杀】伤害+1。",

  ["#mobile__qiangwu"] = "枪舞：弃置一张手牌，或直接点“确定”弃置牌堆顶牌，根据弃牌点数本回合使用【杀】获得增益",
  ["@mobile__qiangwu-phase"] = "枪舞",

  ["$mobile__qiangwu1"] = "兴汉社稷，挥我长枪！",
  ["$mobile__qiangwu2"] = "臂枪走马，枪舞飒飒！",
}

qiangwu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mobile__qiangwu",
  min_card_num = 0,
  max_card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(qiangwu.name, Player.HistoryPhase) == 0
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    if #effect.cards == 0 then
      effect.cards = room:getNCards(1)
    end
    local number = Fk:getCardById(effect.cards[1]).number
    room:moveCardTo(effect.cards, Card.DiscardPile, nil, fk.ReasonDiscard, qiangwu.name, nil, true, player)
    if player.dead then return end
    room:setPlayerMark(player, "@mobile__qiangwu-phase", number)
  end,
})

qiangwu:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and
      player:getMark("@mobile__qiangwu-phase") > 0 and
      data.card.trueName == "slash" and data.card.number > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    if data.card.number <= player:getMark("@mobile__qiangwu-phase") then
      data:setDisresponsive()
      if data.card.number == player:getMark("@mobile__qiangwu-phase") then
        data.additionalDamage = (data.additionalDamage or 0) + 1
      end
    end
  end,
})

qiangwu:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@mobile__qiangwu-phase") > 0 and
      data.card.trueName == "slash" and data.card.number >= player:getMark("@mobile__qiangwu-phase")
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})

qiangwu:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card)
    local number = player:getMark("@mobile__qiangwu-phase")
    if number ~= 0 then
      return card:matchVSPattern("slash|" .. tostring(number) .. "~13")
    end
  end,
  bypass_distances = function (self, player, skill, card)
    local number = player:getMark("@mobile__qiangwu-phase")
    if number ~= 0 then
      return card:matchVSPattern("slash|1~" .. tostring(number))
    end
  end
})

return qiangwu
