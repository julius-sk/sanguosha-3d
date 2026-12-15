-- 调虎离山（改）：对一至两名其他角色使用。目标被移出游戏直到回合结束。你摸一张牌。
-- 「移出游戏」沿用引擎的 PlayerRemoved 标记，并自带不能用牌 / 不能被指定 / 不受伤害、不失去体力、不回复的限制。
local skill = fk.CreateSkill {
  name = "tj__lure_tiger_skill",
}

Fk:loadTranslationTable{
  ["@@tj_lure_tiger-turn"] = "调离",
}

local function removed(p)
  return p:getMark("@@tj_lure_tiger-turn") > 0
end

skill:addEffect("cardskill", {
  prompt = "#tj__lure_tiger_skill",
  min_target_num = 1,
  max_target_num = 2,
  mod_target_filter = function(self, player, to_select, selected)
    return to_select ~= player
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local to = effect.to
    if to.dead then return end
    room:setPlayerMark(to, "@@tj_lure_tiger-turn", 1)
    room:setPlayerMark(to, MarkEnum.PlayerRemoved .. "-turn", 1)
  end,
  on_action = function(self, room, use, finished)
    if finished and not use.from.dead then
      -- 走传进来的 room：AI 推演时 room 是模拟房间，用 use.from:drawCards 会在真实房间里真的摸牌（ai 2026-12-13）
      room:drawCards(use.from, 1, skill.name)
    end
  end,
})

skill:addEffect("prohibit", {
  global = true,
  prohibit_use = function(self, player, card)
    return removed(player)
  end,
  is_prohibited = function(self, from, to, card)
    return to and card and removed(to)
  end,
})
skill:addEffect(fk.PreHpRecover, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and removed(player)
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventRecover()
  end,
})
skill:addEffect(fk.PreHpLost, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and removed(player)
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventHpLost()
  end,
})
skill:addEffect(fk.DamageInflicted, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and removed(player)
  end,
  on_refresh = function(self, event, target, player, data)
    data:preventDamage()
  end,
})

return skill
