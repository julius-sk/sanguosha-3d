
local polus = fk.CreateSkill {
  name = "wzzz__polus",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["wzzz__polus"] = "破虏",
  [":wzzz__polus"] = "主公技，当吴势力角色杀死一名角色后或死亡后，你可以令至多三名角色各摸Y张牌（Y为你此前发动过此技能的次数+1且至多为3）。",

  ["#wzzz__polus-choose"] = "破虏：你可以令至多三名角色各摸%arg张牌",

  ["$wzzz__polus"] = "斩敌复城，扬我江东军威！",
}

polus:addEffect(fk.Deathed, {
  anim_type = "support",
  trigger_times = function (self, event, target, player, data)
    local n = 0
    if data.killer and data.killer.kingdom == "wu" then
      n = n + 1
    end
    if target.kingdom == "wu" then
      n = n + 1
    end
    return n
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(polus.name) and
      ((data.killer and data.killer.kingdom == "wu") or target.kingdom == "wu")
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = math.min(player:usedSkillTimes(polus.name, Player.HistoryGame) + 1, 3)
    local tos = room:askToChoosePlayers(player,{
      min_num = 1,
      max_num = 3,
      targets = room.alive_players,
      prompt = "#wzzz__polus-choose:::" .. n,
      skill_name = polus.name,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local n = math.min(player:usedSkillTimes(polus.name, Player.HistoryGame), 3)
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead then
        p:drawCards(n, polus.name)
      end
    end
  end,
})

return polus
