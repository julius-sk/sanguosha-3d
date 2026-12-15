
local shidi = fk.CreateSkill {
  name = "mini__shidi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__shidi"] = "势敌",
  [":mini__shidi"] = "锁定技，你的回合内，你计算与其他角色的距离-1，你使用【杀】的次数+1，且你使用的黑色【杀】不可被响应；"..
  "你的回合外，其他角色计算与你的距离+1，你不可响应其他角色对你使用的红色【杀】，且你受到红色【杀】造成的伤害后，摸一张牌。",

  ["$mini__shidi1"] = "既知我名，怎敢来犯我境！",
  ["$mini__shidi2"] = "此番败战，皆我技不如人！",
}

shidi:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shidi.name) and data.card.trueName == "slash" then
      if target == player and player.room:getCurrent() == player then
        return data.card.color == Card.Black
      elseif target ~= player and player.room:getCurrent() ~= player then
        return data.card.color == Card.Red
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if target == player then
      player:broadcastSkillInvoke(shidi.name, 1)
      room:notifySkillInvoked(player, shidi.name, "offensive")
      data:setDisresponsive()
    else
      player:broadcastSkillInvoke(shidi.name, 2)
      room:notifySkillInvoked(player, shidi.name, "negative")
      data:setDisresponsive(player)
    end
  end,
})

shidi:addEffect("distance", {
  correct_func = function(self, from, to)
    local n = 0
    if from:hasSkill(shidi.name) and Fk:currentRoom():getCurrent() == from then
      n = n - 1
    end
    if to:hasSkill(shidi.name) and Fk:currentRoom():getCurrent() ~= to then
      n = n + 1
    end
    return n
  end,
})

shidi:addEffect("targetmod", {
  residue_func = function (self, player, skill, scope, card, to)
    if player:hasSkill(shidi.name) and Fk:currentRoom():getCurrent() == player and card and card.trueName == "slash" then
      return 1
    end
  end,
})

shidi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  audio_index = 2,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(shidi.name) and
      data.card and data.card.trueName == "slash" and data.card.color == Card.Red and
      player.room:getCurrent() ~= player
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, shidi.name)
  end,
})

return shidi
