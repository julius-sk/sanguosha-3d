
---@param room AbstractRoom
---@param player Player
---@param friend string
---@return boolean
local function LinjiangFriend(room, player, friend)
  return (room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode")) and
    table.find(room.alive_players, function (p)
      return p.role == player.role and (p.general:endsWith(friend) or p.deputyGeneral:endsWith(friend))
    end) ~= nil
end

---@param room AbstractRoom
---@param player Player
---@param enemy string
---@return boolean
local function LinjiangEnemy(room, player, enemy)
  return (room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode")) and
    table.find(room.alive_players, function (p)
      return p.role ~= player.role and (p.general:endsWith(enemy) or p.deputyGeneral:endsWith(enemy))
    end) ~= nil
end

local linjiang = fk.CreateSkill {
  name = "yanghu__linjiang",
  dynamic_desc = function(self, player)
    local lukang, wangjun = LinjiangEnemy(Fk:currentRoom(), player, "battlefield__lukang"),
      LinjiangFriend(Fk:currentRoom(), player, "battlefield__wangjun")
    if lukang and wangjun then
      return "yanghu__linjiang"
    elseif lukang then
      return "yanghu__linjiang_lukang"
    elseif wangjun then
      return "yanghu__linjiang_wangjun"
    end
    return "dummyskill"
  end,
}

Fk:loadTranslationTable{
  ["yanghu__linjiang"] = "临疆",
  [":yanghu__linjiang"] = "若敌方疆陆抗在场，你发动〖抚境〗结算完成后，可以令一名角色视为使用一张【桃】。"..
  "若友方疆王濬在场，你每轮可发动〖抚境〗次数+1。",

  [":yanghu__linjiang_lukang"] = "若敌方疆陆抗在场，你发动〖抚境〗结算完成后，可以令一名角色视为使用一张【桃】",
  [":yanghu__linjiang_wangjun"] = "若友方疆王濬在场，你每轮可发动〖抚境〗次数+1。",

  ["#yanghu__linjiang-choose"] = "临疆：你可以令一名角色视为使用【桃】",
}

linjiang:addEffect(fk.AfterSkillEffect, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(linjiang.name) and
      data.skill:getSkeleton().name == "fujingy" and
      LinjiangEnemy(player.room, player, "battlefield__lukang") and
      table.find(player.room:getAlivePlayers(false), function (p)
        return p:canUse(Fk:cloneCard("peach", nil, nil, linjiang.name))
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
        return p:canUse(Fk:cloneCard("peach", nil, nil, linjiang.name))
      end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#yanghu__linjiang-choose",
      skill_name = linjiang.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:useVirtualCard("peach", nil, to, to, linjiang.name)
  end,
})

return linjiang
