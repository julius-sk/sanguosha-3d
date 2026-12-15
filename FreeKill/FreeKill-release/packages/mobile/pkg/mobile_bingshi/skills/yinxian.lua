
local yinxian = fk.CreateSkill{
  name = "yinxian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["yinxian"] = "引弦",
  [":yinxian"] = "锁定技，你对你攻击范围内与其距离最远的角色使用的【杀】伤害+1；你于回合外使用一张牌后，你的攻击范围+1。",

  ["@yinxian"] = "攻击范围",

  ["$yinxian1"] = "",
  ["$yinxian2"] = "",
}

yinxian:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yinxian.name) and
      data.card and data.card.trueName == "slash" and data.by_user and
      table.every(player.room:getOtherPlayers(player, false), function (p)
        return not player:inMyAttackRange(p) or player:distanceTo(p) <= player:distanceTo(data.to)
      end)
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

yinxian:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yinxian.name) and
      player.room:getCurrent() ~= player
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, yinxian.name, 1)
  end,

  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(yinxian.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@yinxian", player:getAttackRange())
  end,
})

yinxian:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark(yinxian.name)
  end,
})

return yinxian
