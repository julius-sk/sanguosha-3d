local pingjiang = fk.CreateSkill {
  name = "qshm__pingjiang",
}

Fk:loadTranslationTable{
  ["qshm__pingjiang"] = "平江",
  [":qshm__pingjiang"] = "出牌阶段，你可以移去一名角色的“讨逆”标记，视为对其使用【决斗】。若你因此造成伤害，" ..
  "你本回合使用的【决斗】需要响应的【杀】的数量+1，伤害+1；若你因此受到伤害，此技能本回合失效。",

  ["#qshm__pingjiang"] = "平江：移去一名角色的“讨逆”，视为对其使用【决斗】",
  ["@qshm__pingjiang-turn"] = "平江",

  ["$qshm__pingjiang1"] = "转斗大江南北，所向无不臣服！",
  ["$qshm__pingjiang2"] = "一统江东，以征天下！",
}

pingjiang:addEffect("active", {
  anim_type = "offensive",
  prompt = "#qshm__pingjiang",
  can_use = function(self, player)
    return player:canUse(Fk:cloneCard("duel"))
  end,
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select)
    if to_select:getMark("@@mini__taoni") > 0 then
      local card = Fk:cloneCard("duel")
      card.skillName = pingjiang.name
      return player:canUseTo(card, to_select, { bypass_times = true, bypass_distances = true })
    end
  end,
  on_use = function (self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:setPlayerMark(target, "@@mini__taoni", 0)
    local use = room:useVirtualCard("duel", nil, player, target, pingjiang.name, true)
    if use and use.damageDealt then
      if use.damageDealt[target] then
        room:addPlayerMark(player, "@qshm__pingjiang-turn", 1)
      elseif use.damageDealt[player] then
        room:invalidateSkill(player, pingjiang.name, "-turn")
        room:setPlayerMark(player, "@qshm__pingjiang-turn", 0)
      end
    end
  end,
})

pingjiang:addEffect(fk.TargetSpecified, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@qshm__pingjiang-turn") > 0 and
      data.card.trueName == "duel"
  end,
  on_use = function(self, event, target, player, data)
    data:setResponseTimes(data:getResponseTimes(data.to) + 1, data.to)
  end,
})

pingjiang:addEffect(fk.TargetConfirmed, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:getMark("@qshm__pingjiang-turn") > 0 and
      data.card.trueName == "duel"
  end,
  on_use = function(self, event, target, player, data)
    data:setResponseTimes(data:getResponseTimes(data.from) + 1, data.from)
  end,
})

pingjiang:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@qshm__pingjiang-turn") > 0 and data.card.trueName == "duel"
  end,
  on_refresh = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + player:getMark("@qshm__pingjiang-turn")
  end,
})

return pingjiang
