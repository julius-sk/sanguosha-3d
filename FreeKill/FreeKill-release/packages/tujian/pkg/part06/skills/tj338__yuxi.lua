-- General: tj338__weizhangliao (威张辽)  Skill: tj338__yuxi (驭袭)
-- adapted from tenyear/tenyear_wei/skills/yuxi.lua
local yuxi = fk.CreateSkill{
  name = "tj338__yuxi",
}

Fk:loadTranslationTable{
  ["tj338__yuxi"] = "驭袭",
  [":tj338__yuxi"] = "当你造成或受到伤害时，你可以摸一张牌（你使用这些牌无次数限制）。",

  ["@@tj338__yuxi-inhand"] = "驭袭",
}

local spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuxi.name)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, yuxi.name, "top", "@@tj338__yuxi-inhand")
  end,
}

yuxi:addEffect(fk.DetermineDamageCaused, spec)
yuxi:addEffect(fk.DetermineDamageInflicted, spec)

-- cards drawn by this skill: no times limit, and do not count
yuxi:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card:getMark("@@tj338__yuxi-inhand") > 0
  end,
})

yuxi:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and not data.card:isVirtual() and data.card:getMark("@@tj338__yuxi-inhand") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- AI: free draw, always take it
yuxi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return yuxi
