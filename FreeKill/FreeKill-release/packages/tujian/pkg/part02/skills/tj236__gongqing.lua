-- General: 潘濬 (tj236__panjun) / Skill: 公清 (tj236__gongqing)
-- adapted from tenyear/pkg/tenyear_xinghuo/skills/gongqing.lua (FreeKill community package, GPL-3.0)
local tj236__gongqing = fk.CreateSkill {
  name = "tj236__gongqing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj236__gongqing"] = "公清",
  [":tj236__gongqing"] = "锁定技，当你受到伤害时，若伤害来源的攻击范围：小于3，则此伤害改为1；大于等于3，你摸一张牌。",
}

-- attack range >= 3: draw a card
tj236__gongqing:addEffect(fk.DamageInflicted, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj236__gongqing.name) and
      data.from and data.from:getAttackRange() >= 3
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tj236__gongqing.name)
  end,
})

-- attack range < 3: the damage becomes 1
tj236__gongqing:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj236__gongqing.name) and
      data.from and data.from:getAttackRange() < 3 and data.damage > 1
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1 - data.damage)
  end,
})

return tj236__gongqing
