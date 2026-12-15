
local xixing = fk.CreateSkill {
  name = "ofl_qg2__xixing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg2__xixing"] = "吸星",
  [":ofl_qg2__xixing"] = "锁定技，你登场时将手牌摸至十张。准备阶段，你对所有敌方角色造成1点雷电伤害，然后你回复1点体力。",
}

xixing:addEffect(fk.DrawInitialCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(xixing.name) and
      data.num < 10
  end,
  on_use = function (self, event, target, player, data)
    data.num = 10
  end,
})

xixing:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xixing.name) and player.phase == Player.Start and
      #player:getEnemies() > 0
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player:getEnemies() })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = player:getEnemies()
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          damageType = fk.ThunderDamage,
          skillName = xixing.name,
        }
      end
    end
    if not player.dead then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = xixing.name,
      }
    end
  end,
})

return xixing
