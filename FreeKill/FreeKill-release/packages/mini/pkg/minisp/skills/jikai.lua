local jikai = fk.CreateSkill {
  name = "jikai",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["jikai"] = "激慨",
  [":jikai"] = "锁定技，你的回合外，其他角色不能响应你使用的牌；你的回合内，你不能响应其他角色使用的牌。",

  ["$jikai1"] = "可笑当世芸芸，皆如囚训之鸟，囚畜之兽。",
  ["$jikai2"] = "抑引则违其愿，从容返得自然。",
}

jikai:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(jikai.name) and (data.card.trueName == "slash" or data.card:isCommonTrick()) then
      if player.room.current == player then
        return target ~= player and (data.card:isCommonTrick() or table.contains(data.tos, player))
      else
        return target == player
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(jikai.name)
    if room:getCurrent() == player then
      room:notifySkillInvoked(player, jikai.name, "negative")
      data:setDisresponsive(player)
    else
      room:notifySkillInvoked(player, jikai.name, "offensive")
      data:setDisresponsive(room:getOtherPlayers(player, false))
    end
  end,
})

return jikai
