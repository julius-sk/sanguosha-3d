
local bufo = fk.CreateSkill {
  name = "bufo",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["bufo"] = "不佛",
  [":bufo"] = "锁定技，回合开始时，你对所有距离为1的敌方角色造成1点火焰伤害；你受到大于等于2的伤害时，令此伤害-1。",

  ["$bufo"] = "地狱未空，誓不成佛。",
}

bufo:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bufo.name) and
      table.find(player:getEnemies(), function (p)
        return player:compareDistance(p, 1, "==")
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(player:getEnemies(), function (p)
      return player:compareDistance(p, 1, "==")
    end)
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if not p.dead then
        room:doIndicate(player, { p })
        room:damage{
          from = player,
          to = p,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = bufo.name,
        }
      end
    end
  end,
})

bufo:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bufo.name) and
      data.damage > 1
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(-1)
  end
})

return bufo
