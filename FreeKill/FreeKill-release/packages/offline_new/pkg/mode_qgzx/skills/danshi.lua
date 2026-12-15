
local danshi = fk.CreateSkill {
  name = "ofl_qg__danshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__danshi"] = "啖噬",
  [":ofl_qg__danshi"] = "锁定技，当你受到伤害时，此伤害+X（X为你拥有的“噬”数），然后你移去一枚“噬”。",

  ["@ofl_qg__danshi"] = "噬",
}

danshi:addEffect(fk.DamageInflicted, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(danshi.name) and
      player:getMark("@ofl_qg__danshi") > 0
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(player:getMark("@ofl_qg__danshi"))
    player.room:removePlayerMark(player, "@ofl_qg__danshi", 1)
  end,
})

danshi:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@ofl_qg__danshi", 0)
end)

return danshi
