local xianshang = fk.CreateSkill{
  name = "mini__xianshang",
}

Fk:loadTranslationTable{
  ["mini__xianshang"] = "献觞",
  [":mini__xianshang"] = "出牌阶段，若场上没有处于“酒”状态的角色，你可以弃置X张牌并选择一名角色（X为此技能本阶段发动次数），"..
  "你摸一张牌并令其视为使用一张【酒】。",

  ["#mini__xianshang"] = "献觞：弃置%arg张牌，摸一张牌，令一名角色视为使用【酒】",

  ["$mini__xianshang1"] = "若为汉室大义，小女何妨多饮几杯。",
  ["$mini__xianshang2"] = "饮罢此杯，小女再为太师助兴。",
}

xianshang:addEffect("active", {
  anim_type = "drawcard",
  prompt = function(self, player)
    return "#mini__xianshang:::" .. player:usedSkillTimes(xianshang.name, Player.HistoryPhase)
  end,
  card_num = function(self, player)
    return player:usedSkillTimes(xianshang.name, Player.HistoryPhase)
  end,
  target_num = 1,
  can_use = function (self, player)
    return not table.find(Fk:currentRoom().alive_players, function (p)
      return p.drank > 0
    end)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < player:usedSkillTimes(xianshang.name, Player.HistoryPhase) and not player:prohibitDiscard(to_select)
  end,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    if #effect.cards > 0 then
      room:throwCard(effect.cards, xianshang.name, player, player)
    end
    if not player.dead then
      player:drawCards(1, xianshang.name)
    end
    if not target.dead then
      room:useVirtualCard("analeptic", nil, target, target, xianshang.name, false)
    end
  end
})

return xianshang
