
local diting = fk.CreateSkill {
  name = "ofl_qg__diting",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__diting"] = "谛听",
  [":ofl_qg__diting"] = "锁定技，你登场时废除坐骑栏；你计算与其他角色的距离-1，其他角色计算与你的距离+1；你的坐骑牌仅能重铸。",

  ["#ofl_qg__diting"] = "谛听：你的坐骑牌仅能重铸",

  ["$ofl_qg__diting"] = "静虑深密，犹如秘藏。",
}

diting:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#ofl_qg__diting",
  card_num = 1,
  target_num = 0,
  can_use = Util.TrueFunc,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and
      (Fk:getCardById(to_select).sub_type == Card.SubtypeOffensiveRide or
      Fk:getCardById(to_select).sub_type == Card.SubtypeDefensiveRide)
  end,
  on_use = function(self, room, effect)
    room:recastCard(effect.cards, effect.from, diting.name)
  end,
})

diting:addEffect(fk.EventAcquireSkill, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(diting.name) and
      data.skill:getSkeleton() == diting
  end,
  on_use = function(self, event, target, player, data)
    player.room:abortPlayerArea(player, { Player.OffensiveRideSlot, Player.DefensiveRideSlot })
  end,
})

diting:addEffect("distance", {
  correct_func = function(self, from, to)
    local n = 0
    if to:hasSkill(diting.name) then
      n = n + 1
    end
    if from:hasSkill(diting.name) then
      n = n - 1
    end
    return n
  end,
})

diting:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return player:hasSkill(diting.name) and
      (card.sub_type == Card.SubtypeOffensiveRide or card.sub_type == Card.SubtypeDefensiveRide)
  end,
})

return diting
