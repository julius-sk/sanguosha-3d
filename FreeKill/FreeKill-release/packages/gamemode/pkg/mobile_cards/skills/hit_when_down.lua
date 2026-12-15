
local skill = fk.CreateSkill {
  name = "hit_when_down_skill",
}

skill:addEffect("cardskill", {
  prompt = "#hit_when_down_skill",
  target_num = 1,
  mod_target_filter = Util.TrueFunc,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    room:addSkill(skill.name)
    local target = effect.to
    if not target.dead then
      room:addPlayerMark(target, "@hit_when_down", 1)
    end
  end,
})

skill:addEffect(fk.Damaged, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@hit_when_down") > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local times = player:getMark("@hit_when_down")
    room:setPlayerMark(player, "@hit_when_down", 0)

    for _ = 1, times do
      room:loseHp(player, data.damage, skill.name)
      if not player:isAlive() then
        break
      end
    end
  end,
})

return skill
