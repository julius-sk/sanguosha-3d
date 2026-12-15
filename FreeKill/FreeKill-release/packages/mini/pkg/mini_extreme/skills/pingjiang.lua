local pingjiang = fk.CreateSkill {
  name = "mini__pingjiang"
}

Fk:loadTranslationTable{
  ["mini__pingjiang"] = "平江",
  [":mini__pingjiang"] = "出牌阶段，你可选择一名有“讨逆”标记的角色，移去其“讨逆”，视为对其使用【决斗】。每回合限一次，若其受到了此【决斗】的伤害，" ..
  "你此回合使用的【决斗】目标角色需要打出【杀】的数量+1，对目标角色造成的伤害+1；否则此技能此回合失效。",

  ["#mini__pingjiang"] = "平江：移去一名角色的“讨逆”，视为对其使用【决斗】",
  ["@@mini__pingjiang-turn"] = "平江",

  ["$mini__pingjiang1"] = "一山难存二虎，东吴岂容二王？",
  ["$mini__pingjiang2"] = "九州东南，尽是孙家天下。",
}

pingjiang:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mini__pingjiang",
  can_use = function(self, player)
    return player:canUse(Fk:cloneCard("duel"))
  end,
  target_num = 1,
  target_filter = function (self, player, to_select)
    if to_select:getMark("@@mini__taoni") > 0 then
      local card = Fk:cloneCard("duel")
      card.skillName = pingjiang.name
      return player:canUseTo(card, to_select, { bypass_times = true, bypass_distances = true })
    end
  end,
  card_num = 0,
  card_filter = Util.FalseFunc,
  on_use = function (self, room, effect)
    ---@type string
    local skillName = pingjiang.name
    local player = effect.from
    local target = effect.tos[1]
    room:setPlayerMark(target, "@@mini__taoni", 0)
    local use = room:useVirtualCard("duel", nil, player, target, skillName, true)
    if use and use.damageDealt then
      if use.damageDealt[target] then
        room:setPlayerMark(player, "@@mini__pingjiang-turn", 1)
      else
        room:invalidateSkill(player, skillName, "-turn")
        room:setPlayerMark(player, "@@mini__pingjiang-turn", 0)
      end
    end
  end,
})

pingjiang:addEffect(fk.TargetSpecified, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@mini__pingjiang-turn") > 0 and
      data.card.trueName == "duel"
  end,
  on_use = function(self, event, target, player, data)
    data:setResponseTimes(data:getResponseTimes(data.to) + 1, data.to)
  end,
})

pingjiang:addEffect(fk.TargetConfirmed, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:getMark("@@mini__pingjiang-turn") > 0 and
      data.card.trueName == "duel"
  end,
  on_use = function(self, event, target, player, data)
    data:setResponseTimes(data:getResponseTimes(data.from) + 1, data.from)
  end,
})

pingjiang:addEffect(fk.DamageCaused, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.by_user and
      player:getMark("@@mini__pingjiang-turn") > 0 and data.card.trueName == "duel"
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return pingjiang
