
local huxiao = fk.CreateSkill {
  name = "ty_m__huxiao",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) > 0 then
      return "ty_m__huxiao_inner"
    end
  end,
}

Fk:loadTranslationTable {
  ["ty_m__huxiao"] = "虎啸",
  [":ty_m__huxiao"] = "锁定技，你造成火焰伤害后，受到此伤害的角色摸一张牌，本回合你对这些角色使用牌无次数限制。",

  [":ty_m__huxiao_inner"] = "锁定技，你造成火焰伤害后，本回合你对这些角色使用牌无次数限制。",

  ["@@ty_m__huxiao-turn"] = "虎啸",

  ["$ty_m__huxiao1"] = "",
  ["$ty_m__huxiao2"] = "",
}

huxiao:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huxiao.name) and
      data.damageType == fk.FireDamage and not data.to.dead
  end,
  on_use = function(self, event, target, player, data)
    if player:getMark(huxiao.name) == 0 then
      data.to:drawCards(1, huxiao.name)
      if data.to.dead then return end
    end
    player.room:addTableMarkIfNeed(data.to, "@@ty_m__huxiao-turn", player.id)
  end,
})

huxiao:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huxiao.name) and
      table.contains(data.to:getTableMark("@@ty_m__huxiao-turn"), player.id) and
      not data.use.extraUse
  end,
  on_use = function(self, event, target, player, data)
    player:addCardUseHistory(data.card.trueName, -1)
    data.use.extraUse = true
  end
})

huxiao:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(to:getTableMark("@@ty_m__huxiao-turn"), player.id)
  end,
})

huxiao:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, huxiao.name, 0)
end)

return huxiao
