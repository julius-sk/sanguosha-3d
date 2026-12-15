
local shiliw = fk.CreateSkill {
  name = "shiliw",
  related_skills = { "mouji" },
}

Fk:loadTranslationTable{
  ["shiliw"] = "仕厉",
  [":shiliw"] = "每轮开始时，你可以将武将牌翻面。"..
  "若你的武将牌背面向上，你成为其他角色使用【杀】的目标后，可以视为对其使用一张【杀】，"..
  "若你以此法使用的【杀】造成伤害，你摸一张牌且该角色使用的【杀】无效。"..
  "当你进入濒死状态时，若你的武将牌背面向上，你可以复原武将牌并将体力值回复至1点。"..
  "你的武将牌翻回正面时，你获得〖谋济〗直到本轮结束，你因此失去〖谋济〗时，进行一个额外的回合。",

  ["#shiliw-invoke"] = "仕厉：你可以翻面",
  ["#shiliw-slash"] = "仕厉：你可以视为对 %dest 使用【杀】，若造成伤害则摸一张牌且其对你使用的【杀】无效",
  ["#shiliw-recover"] = "仕厉：你可以复原武将牌，将体力值回复至1点",

  ["$shiliw1"] = "",
  ["$shiliw2"] = "",
}

shiliw:addEffect(fk.RoundStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shiliw.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shiliw.name,
      prompt = "#shiliw-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:turnOver()
  end,
})

shiliw:addEffect(fk.TargetConfirmed, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shiliw.name) and
      not player.faceup and data.card.trueName == "slash" and
      data.from and data.from ~= player and not data.from.dead and
      not player:isProhibited(data.from, Fk:cloneCard("slash", nil, nil, shiliw.name))
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shiliw.name,
      prompt = "#shiliw-slash::"..data.from.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = room:useVirtualCard("slash", nil, player, data.from, shiliw.name, true)
    if use and use.damageDealt and not player.dead then
      player:drawCards(1, shiliw.name)
      data.use:setNullified()
    end
  end,
})

shiliw:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shiliw.name) and
      player.hp < 1 and not player.faceup
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shiliw.name,
      prompt = "#shiliw-recover",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:reset()
    if player.hp < 1 and not player.dead then
      room:recover{
        who = player,
        num = 1 - player.hp,
        recoverBy = player,
        skillName = shiliw.name,
      }
    end
  end,
})

shiliw:addEffect(fk.TurnedOver, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shiliw.name) and
      player.faceup
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "shiliw-round", 1)
    room:handleAddLoseSkills(player, "mouji")
  end,
})

shiliw:addEffect(fk.RoundEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:getMark("shiliw-round") > 0 and player:hasSkill("mouji", true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "-mouji")
    if not player.dead then
      player:gainAnExtraTurn(true, shiliw.name)
    end
  end,
})

return shiliw
