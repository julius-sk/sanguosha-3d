
local skill = fk.CreateSkill {
  name = "icing_on_cake_skill",
}

skill:addEffect("cardskill", {
  prompt = "#icing_on_cake_skill",
  target_num = 1,
  mod_target_filter = Util.TrueFunc,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    room:addSkill(skill.name)
    local target = effect.to
    if not target.dead then
      room:addPlayerMark(target, "@icing_on_cake", 1)
    end
  end,
})

skill:addEffect(fk.AfterCardsMove, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if player:getMark("@icing_on_cake") > 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local times = player:getMark("@icing_on_cake")
    room:setPlayerMark(player, "@icing_on_cake", 0)
    local n = 0
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Card.PlayerHand then
        n = n + #move.moveInfo
      end

      if n >= 5 then
        n = 5
        break
      end
    end

    for _ = 1, times do
      player:drawCards(n, skill.name)
      if not player:isAlive() then
        break
      end
    end
  end,
})

return skill
