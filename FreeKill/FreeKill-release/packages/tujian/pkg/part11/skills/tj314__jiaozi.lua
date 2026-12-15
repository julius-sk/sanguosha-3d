-- General: 军麹义 (tj314__junquyi) / Skill: 骄恣 (tj314__jiaozi)  -- original
local jiaozi = fk.CreateSkill {
  name = "tj314__jiaozi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj314__jiaozi"] = "骄恣",
  [":tj314__jiaozi"] = "锁定技，当你造成伤害时，若你的手牌数全场最多，此伤害+1。当你对一名其他角色造成伤害后，其非锁定技失效直到当前回合结束。",
  ["@@tj314__jiaozi-turn"] = "骄恣 技能失效",
}

jiaozi:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiaozi.name) and
      table.every(player.room:getOtherPlayers(player, false), function(p)
        return p:getHandcardNum() <= player:getHandcardNum()
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

jiaozi:addEffect(fk.Damage, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiaozi.name) and data.to ~= player and not data.to.dead and
      data.to:getMark("@@tj314__jiaozi-turn") == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(data.to, "@@tj314__jiaozi-turn", 1)
  end,
})

jiaozi:addEffect("invalidity", {
  global = true,
  invalidity_func = function(self, from, skill)
    return from:getMark("@@tj314__jiaozi-turn") > 0 and skill:isPlayerSkill(from) and
      not skill:hasTag(Skill.Compulsory)
  end,
})

return jiaozi
