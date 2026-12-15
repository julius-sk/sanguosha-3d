-- General: 陆抗 (tj210__lukang)
-- Skill: 谦节 (tj210__qianjie)
-- adapted from shzl/pkg/thunder/skills/qianjie.lua (GPL-3.0)
local tj210__qianjie = fk.CreateSkill {
  name = "tj210__qianjie",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj210__qianjie"] = "谦节",
  [":tj210__qianjie"] = "锁定技，你不能被横置，且不能成为延时类锦囊牌和其他角色拼点的目标。",
}

tj210__qianjie:addEffect(fk.BeforeChainStateChange, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj210__qianjie.name) and not player.chained
  end,
  on_use = function (self, event, target, player, data)
    data.prevented = true
  end,
})
tj210__qianjie:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return to:hasSkill(tj210__qianjie.name) and card and card.sub_type == Card.SubtypeDelayedTrick
  end,
  prohibit_pindian = function(self, from, to)
    return to:hasSkill(tj210__qianjie.name)
  end
})

return tj210__qianjie
