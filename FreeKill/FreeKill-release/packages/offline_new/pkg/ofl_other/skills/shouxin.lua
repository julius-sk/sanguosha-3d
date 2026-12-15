local shouxin = fk.CreateSkill {
  name = "shouxin",
}

Fk:loadTranslationTable{
  ["shouxin"] = "守心",
  [":shouxin"] = "当你造成属性伤害后，你摸一张牌；当你成为其他角色使用牌的目标时，你可以移去一枚“龙怒”取消之。",

  ["#shouxin-invoke"] = "守心：你可以移去一枚“龙怒”标记，取消 %src 对你使用的 %arg",
}

shouxin:addEffect(fk.Damage, {
  can_trigger = function(self, event, target, player, data)
    return target == player and data.damageType ~= fk.NormalDamage and player:hasSkill(shouxin.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, shouxin.name)
  end,
})

shouxin:addEffect(fk.TargetConfirming, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      data.from ~= player and
      player:hasSkill(shouxin.name) and
      player:getMark("@longchen_longnu") > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(
      player,
      {
        skill_name = shouxin.name,
        prompt = "#shouxin-invoke:" .. data.from.id .. "::" .. data.card:toLogString(),
      }
    )
  end,
  on_use = function(self, event, target, player, data)
    player.room:removePlayerMark(player, "@longchen_longnu")
    data:cancelTarget(player)
  end,
})

return shouxin
