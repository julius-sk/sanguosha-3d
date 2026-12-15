local liangying = fk.CreateSkill{
  name = "guandu__liangying",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["guandu__liangying"] = "粮营",
  [":guandu__liangying"] = "锁定技，若你有“粮”，友方角色摸牌阶段摸牌数+1；当你失去所有“粮”后，你减1点体力上限，然后令敌方角色各摸两张牌。",
}

liangying:addEffect(fk.DrawNCards, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(liangying.name) and target:isFriend(player) and
      player:getMark("@guandu_grain") > 0 and not target.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    data.n = data.n + 1
  end,
})

liangying:addEffect(fk.AfterSkillEffect, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(liangying.name) and
      data.skill.name == "guandu__cangchu" and player:getMark("@guandu_grain") == 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    for _, p in ipairs(room:getAlivePlayers()) do
      if p:isEnemy(player) and not p.dead then
        p:drawCards(2, liangying.name)
      end
    end
  end,
})

return liangying
