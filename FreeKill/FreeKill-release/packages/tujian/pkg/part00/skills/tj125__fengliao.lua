-- General: 庞统 (tj125__pangtong)
-- Skill: 凤燎 (tj125__fengliao)
-- adapted from tenyear/pkg/tenyear_sp/skills/fengliao.lua (GPL-3.0)
local tj125__fengliao = fk.CreateSkill {
  name = "tj125__fengliao",
  tags = { Skill.Compulsory, Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj125__fengliao"] = "凤燎",
  [":tj125__fengliao"] = "转换技，锁定技，当你使用牌指定唯一目标后，①你令其摸一张牌；②你对其造成1点火焰伤害。",
}

tj125__fengliao:addEffect(fk.TargetSpecified, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj125__fengliao.name) and
      data:isOnlyTarget(data.to) and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getSwitchSkillState(tj125__fengliao.name, true) == fk.SwitchYang then
      data.to:drawCards(1, tj125__fengliao.name)
    else
      room:damage{
        from = player,
        to = data.to,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = tj125__fengliao.name,
      }
    end
  end,
})

return tj125__fengliao
