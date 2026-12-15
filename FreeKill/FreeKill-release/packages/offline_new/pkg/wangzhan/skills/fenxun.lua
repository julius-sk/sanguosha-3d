
local fenxun = fk.CreateSkill{
  name = "wzzz__fenxun",
}

Fk:loadTranslationTable{
  ["wzzz__fenxun"] = "奋迅",
  [":wzzz__fenxun"] = "出牌阶段限一次，你可以弃置一张牌并选择一名其他角色，然后本回合你计算与其的距离视为1，"..
  "若如此做，此阶段结束时，若你本阶段使用【杀】对距离1以内的角色造成过至少2点伤害，你可以摸两张牌。",

  ["#wzzz__fenxun"] = "奋迅：弃置一张牌并选择一名其他角色，本回合计算与其距离视为1",
  ["#wzzz__fenxun-draw"] = "奋迅：是否摸两张牌？",

  ["$wzzz__fenxun1"] = "取封侯爵赏，正在今日！",
  ["$wzzz__fenxun2"] = "给我拉过来！",
}

fenxun:addEffect("active", {
  anim_type = "offensive",
  prompt = "#wzzz__fenxun",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(fenxun.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and not to_select:isNude() and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:throwCard(effect.cards, fenxun.name, player, player)
    if not player.dead and not target.dead then
      room:addTableMark(player, "wzzz__fenxun-turn", target.id)
    end
  end,
})

fenxun:addEffect("distance", {
  fixed_func = function(self, from, to)
    if table.contains(from:getTableMark("wzzz__fenxun-turn"), to.id) then
      return 1
    end
  end,
})

fenxun:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fenxun.name) and player.phase == Player.Play and
      player:getMark("wzzz__fenxun-turn") ~= 0 and player:getMark("wzzz__fenxun-phase") > 1
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = fenxun.name,
      prompt = "#wzzz__fenxun-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, fenxun.name)
  end,
})

fenxun:addEffect(fk.BeforeHpChanged, {
  can_refresh = function(self, event, target, player, data)
    return data.damageEvent and data.damageEvent.card and data.damageEvent.card.trueName == "slash" and
      player == data.damageEvent.from and player:compareDistance(target, 2, "<")
  end,
  on_refresh = function(self, event, target, player, data)
    data.damageEvent.extra_data = data.damageEvent.extra_data or {}
    data.damageEvent.extra_data.wzzz__fenxun = true
  end,
})

fenxun:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("wzzz__fenxun-turn") ~= 0 and
      (data.extra_data or {}).wzzz__fenxun
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "wzzz__fenxun-phase", 1)
  end,
})

return fenxun
