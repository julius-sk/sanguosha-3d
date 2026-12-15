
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
  name = "lukang__linjiang",
  dynamic_desc = function(self, player)
    if not LinjiangEnemy(Fk:currentRoom(), player, "battlefield__yanghu") then
      return "dummyskill"
    end
  end,
}

Fk:loadTranslationTable{
  ["lukang__linjiang"] = "临疆",
  [":lukang__linjiang"] = "若敌方疆羊祜在场，你发动〖备戎〗将手牌调整至未选择的一项后，可以令一名角色视为使用一张【酒】。",

  ["#lukang__linjiang-choose"] = "临疆：你可以令一名角色视为使用【酒】",
}

linjiang:addEffect(fk.AfterSkillEffect, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(linjiang.name) and
      data.skill.name == "#beirong_2_trig" and
      LinjiangEnemy(player.room, player, "battlefield__yanghu") and
      table.find(player.room:getAlivePlayers(false), function (p)
        return p:canUse(Fk:cloneCard("analeptic", nil, nil, linjiang.name))
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
        return p:canUse(Fk:cloneCard("analeptic", nil, nil, linjiang.name))
      end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#lukang__linjiang-choose",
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
    player.room:useVirtualCard("analeptic", nil, to, to, linjiang.name)
  end,
})

return linjiang
