-- 谋王基 (tj041__mouwangji) / 进趋 (tj041__jinqu)
-- adapted from shzl/pkg/shadow/skills/jinqu.lua (FreeKill community package, GPL-3.0)

local tj041__jinqu = fk.CreateSkill {
  name = "tj041__jinqu",
}

Fk:loadTranslationTable{
  ["tj041__jinqu"] = "进趋",
  [":tj041__jinqu"] = "每个回合结束时，你摸X张牌。（X为你本回合发动“奇制”的目标数）",
}

tj041__jinqu:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj041__jinqu.name) and player:getMark("@tj041__qizhi-turn") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    -- "@tj041__qizhi-turn" counts the targets chosen by tj041__qizhi this turn (one per invocation)
    player:drawCards(player:getMark("@tj041__qizhi-turn"), tj041__jinqu.name)
  end,
})

return tj041__jinqu
