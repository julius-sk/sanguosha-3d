
local jiuji = fk.CreateSkill {
  name = "jiuji",
}

Fk:loadTranslationTable{
  ["jiuji"] = "就计",
  [":jiuji"] = "每轮结束后，你可以令两名角色依次执行一个仅能对对方使用牌且双方技能互换的额外回合。",

  ["#jiuji-choose"] = "就计：选择两名角色，依次执行一个仅能对对方使用牌且双方技能互换的额外回合！",
}

jiuji:addEffect(fk.RoundEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiuji.name) and #player.room.alive_players > 1
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 2,
      max_num = 2,
      prompt = "#jiuji-choose",
      skill_name = jiuji.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    local skills1, skills2 = tos[1]:getSkillNameList(), tos[2]:getSkillNameList()
    room:handleAddLoseSkills(tos[1], "-"..table.concat(skills1, "|-").."|"..table.concat(skills2, "|"))
    room:handleAddLoseSkills(tos[2], "-"..table.concat(skills2, "|-").."|"..table.concat(skills1, "|"))
    for i = 1, 2 do
      if not tos[i].dead then
        room:setPlayerMark(tos[i], jiuji.name, i == 1 and tos[2] or tos[1])
        tos[i]:gainAnExtraTurn(false, jiuji.name)
        room:setPlayerMark(tos[i], jiuji.name, 0)
      end
    end
    room:handleAddLoseSkills(tos[1], "-"..table.concat(skills2, "|-").."|"..table.concat(skills1, "|"))
    room:handleAddLoseSkills(tos[2], "-"..table.concat(skills1, "|-").."|"..table.concat(skills2, "|"))
  end,
})

jiuji:addEffect("prohibit", {
  is_prohibited = function (self, from, to, card)
    if from and from:getMark(jiuji.name) ~= 0 and Fk:currentRoom():getCurrent() == from and to and card then
      return to ~= from:getMark(jiuji.name)
    end
  end,
})

return jiuji
