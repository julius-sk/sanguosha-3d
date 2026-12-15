local jieying = fk.CreateSkill {
  name = "mini__jieying",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__jieying"] = "结营",
  [":mini__jieying"] = "锁定技，你始终处于连环状态；当你受到属性伤害时，你摸一张牌；"..
  "处于连环状态的角色手牌上限+2；结束阶段，你横置一名其他角色。",

  ["$mini__jieying1"] = "结连营之策，拒暴虐之贼！",
  ["$mini__jieying2"] = "兄弟三人结义志，桃园英气久长存。",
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

jieying:addEffect(fk.DamageInflicted, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieying.name) and data.damageType ~= fk.NormalDamage
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, jieying.name)
  end,
})

jieying:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieying.name) and player.phase == Player.Finish and
      table.find(player.room.alive_players, function(p)
        return p ~= player and not p.chained
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = table.filter(room.alive_players, function(p)
      return p ~= player and not p.chained
    end)
    if #to > 1 then
      to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = to,
        skill_name = jieying.name,
        prompt = "#jieying-choose",
        cancelable = false,
      })
    end
    to = to[1]
    room:doIndicate(player, {to})
    to:setChainState(true)
  end,
})

jieying:addEffect("maxcards", {
  correct_func = function(self, player)
    if player.chained then
      local num = #table.filter(Fk:currentRoom().alive_players, function(p)
        return p:hasSkill(jieying.name)
      end)
      return 2 * num
    end
  end,
})

return jieying
