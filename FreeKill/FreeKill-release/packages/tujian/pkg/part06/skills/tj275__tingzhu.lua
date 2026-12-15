-- General: tj275__weiyanliangwenchou (威颜良&文丑)  Skill: tj275__tingzhu (庭柱)
-- original
local tingzhu = fk.CreateSkill{
  name = "tj275__tingzhu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj275__tingzhu"] = "庭柱",
  [":tj275__tingzhu"] = "锁定技，你的起始手牌数+4。摸牌阶段，若你手牌数小于2，你多摸4张牌。",
}

tingzhu:addEffect(fk.DrawInitialCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tingzhu.name)
  end,
  on_use = function(self, event, target, player, data)
    data.num = data.num + 4
  end,
})

tingzhu:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tingzhu.name) and player:getHandcardNum() < 2
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 4
  end,
})

return tingzhu
