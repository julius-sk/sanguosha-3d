
local huoxing = fk.CreateSkill {
  name = "huoxing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["huoxing"] = "火刑",
  [":huoxing"] = "锁定技，你死亡时，你对所有其他角色各造成1点火焰伤害。",

  ["$huoxing"] = "火海炼狱，普世之刑！",
}

huoxing:addEffect(fk.Death, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huoxing.name, false, true)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player.room:getOtherPlayers(player) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = huoxing.name,
        }
      end
    end
  end,
})

return huoxing
