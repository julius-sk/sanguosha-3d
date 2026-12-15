local skill = fk.CreateSkill {
  name = "wd_stop_thirst_skill",
}

skill:addEffect("cardskill", {
  prompt = "#wd_stop_thirst_skill",
  mod_target_filter = Util.TrueFunc,
  target_num = 1,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local player = effect.from
    local target = effect.to
    if target.dead then return end
    if table.every(room.alive_players, function(p)
      return p:getHandcardNum() >= target:getHandcardNum()
    end) then
      target:drawCards(2, skill.name)
    end
    if not target.dead and table.every(room.alive_players, function(p)
      return p.hp >= target.hp
    end) then
      room:recover{
        who = target,
        num = 1,
        card = effect.card,
        recoverBy = player,
        skillName = skill.name,
      }
    end
  end,
})

return skill
