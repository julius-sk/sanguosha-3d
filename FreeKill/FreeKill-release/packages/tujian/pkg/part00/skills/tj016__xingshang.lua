-- General: 威曹丕 (tj016__weicaopi)
-- Skill: 行殇 (tj016__xingshang)
-- adapted from shzl/pkg/forest/skills/xingshang.lua (GPL-3.0)
local tj016__xingshang = fk.CreateSkill {
  name = "tj016__xingshang",
}

Fk:loadTranslationTable{
  ["tj016__xingshang"] = "行殇",
  [":tj016__xingshang"] = "当其他角色死亡时，你可以获得其所有牌。",
}

tj016__xingshang:addEffect(fk.Death, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj016__xingshang.name) and not target:isNude()
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, target:getCardIds("he"), false, fk.ReasonPrey, player, tj016__xingshang.name)
  end,
})

-- AI：白拿牌，总是发动
tj016__xingshang:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj016__xingshang
