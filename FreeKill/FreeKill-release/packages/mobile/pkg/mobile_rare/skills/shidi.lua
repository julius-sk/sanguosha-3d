local shidi = fk.CreateSkill {
  name = "shidi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["shidi"] = "势敌",
  [":shidi"] = "锁定技，你的回合内，你计算与其他角色的距离-1，你使用黑色【杀】不能被响应；"..
  "你的回合外，其他角色计算与你的距离+1，你不能响应其他角色对你使用的红色【杀】。",

  ["$shidi1"] = "诈败以射之，其必死矣！",
  ["$shidi2"] = "呃啊，中其拖刀计矣！",
}

shidi:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shidi.name) and data.card.trueName == "slash" then
      if player.room:getCurrent() == player then
        return data.card.color == Card.Black and target == player
      else
        return data.card.color == Card.Red and target ~= player and table.contains(data.tos, player)
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if room:getCurrent() == player then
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

return shidi
