local skill = fk.CreateSkill {
  name = "at_one_fling_skill",
}

skill:addEffect("cardskill", {
  prompt = "#at_one_fling_skill",
  mod_target_filter = Util.TrueFunc,
  can_use = Util.CanUseToSelf,
  on_effect = function(self, room, effect)
    if effect.to.dead then return end
    room:setPlayerMark(effect.to, "at_one_fling-turn", 1)
  end,
})

skill:addEffect("targetmod", {
  global = true,
  bypass_distances = function (self, player, skill, card, to)
    return player:getMark("at_one_fling-turn") > 0
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return player:getMark("at_one_fling-turn") > 0
  end,
})

return skill
