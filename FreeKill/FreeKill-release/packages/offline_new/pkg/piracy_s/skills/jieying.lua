
local jieying = fk.CreateSkill {
  name = "ofl__jieying",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__jieying"] = "结营",
  [":ofl__jieying"] = "锁定技，你永久横置，所有横置角色只能受到属性伤害；回合结束时，你令一名其他角色横置。",

  ["$ofl__jieying1"] = "结连营之策，拒暴虐之贼！",
  ["$ofl__jieying2"] = "兄弟三人结义志，桃园英气久长存。",
}

jieying:addEffect(fk.GameStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jieying.name) and not player.chained
  end,
  on_use = function (self, event, target, player, data)
    player:setChainState(true)
  end,
})

jieying:addEffect(fk.EventAcquireSkill, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and data.skill.name == jieying.name and not player.chained and not player.dead
  end,
  on_use = function (self, event, target, player, data)
    player:setChainState(true)
  end,
})

jieying:addEffect(fk.BeforeChainStateChange, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieying.name) and player.chained
  end,
  on_use = function (self, event, target, player, data)
    data.prevented = true
  end,
})

jieying:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jieying.name) and
      target.chained and data.damageType == fk.NormalDamage
  end,
  on_use = function (self, event, target, player, data)
    data:preventDamage()
  end,
})

jieying:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieying.name) and
      table.find(player.room.alive_players, function(p)
        return p ~= player and not p.chained
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return p ~= player and not p.chained
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = jieying.name,
      prompt = "#jieying-choose",
      cancelable = false,
    })[1]
    to:setChainState(true)
  end,
})

local AI = Fk.Ltk.AI
jieying:addAI(AI.reuse("jieying", AI.ChoosePlayersStrategy))

return jieying
