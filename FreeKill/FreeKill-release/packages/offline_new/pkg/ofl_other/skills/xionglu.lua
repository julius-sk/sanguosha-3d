local xionglu = fk.CreateSkill{
  name = "xionglu",
}

Fk:loadTranslationTable{
  ["xionglu"] = "凶戮",
  [":xionglu"] = "你可以将一张♠手牌当【酒】使用；你使用【酒】无次数限制；你使用的【酒】【杀】需X张【闪】才能抵消"..
  "（X为此【杀】受【酒】效果强化的次数）。",

  ["#xionglu"] = "凶戮：你可以将一张♠手牌当【酒】使用",

  ["$xionglu1"] = "",
  ["$xionglu2"] = "",
}

xionglu:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "analeptic",
  prompt = "#xionglu",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|spade|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return nil end
    local c = Fk:cloneCard("analeptic")
    c.skillName = xionglu.name
    c:addSubcard(cards[1])
    return c
  end,
})

xionglu:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope)
    return player:hasSkill(xionglu.name) and skill.trueName == "analeptic_skill" and scope == Player.HistoryTurn
  end,
})

xionglu:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xionglu.name) and
      data.card.trueName == "slash" and data.extra_data and data.extra_data.drankBuff
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:setResponseTimes(data.extra_data.drankBuff, data.to)
  end,
})

return xionglu