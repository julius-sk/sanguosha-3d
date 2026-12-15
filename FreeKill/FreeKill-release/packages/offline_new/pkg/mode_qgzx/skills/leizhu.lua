
local leizhu = fk.CreateSkill {
  name = "leizhu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["leizhu"] = "雷诛",
  [":leizhu"] = "锁定技，你死亡时，对所有其他角色依次造成1点雷电伤害。",

  ["$leizhu"] = "你们皆要受到株连罪行。",
}

leizhu:addEffect(fk.Death, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(leizhu.name, false, true)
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
          damageType = fk.ThunderDamage,
          skillName = leizhu.name,
        }
      end
    end
  end
})

return leizhu
