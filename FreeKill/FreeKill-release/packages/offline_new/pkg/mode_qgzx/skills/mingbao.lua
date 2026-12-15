
local mingbao = fk.CreateSkill {
  name = "mingbao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mingbao"] = "冥爆",
  [":mingbao"] = "锁定技，你死亡时，你对所有其他角色各造成1点火焰伤害。",
}

mingbao:addEffect(fk.Death, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mingbao.name, false, true)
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
          skillName = mingbao.name,
        }
      end
    end
  end
})

return mingbao
