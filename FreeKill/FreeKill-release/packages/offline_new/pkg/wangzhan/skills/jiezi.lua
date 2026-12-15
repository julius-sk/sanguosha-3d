
local jiezi = fk.CreateSkill{
  name = "wzzz__jiezi",
}

Fk:loadTranslationTable{
  ["wzzz__jiezi"] = "截辎",
  [":wzzz__jiezi"] = "其他角色跳过摸牌阶段后，你可以令一名角色摸一张牌。",

  ["#wzzz__jiezi-choose"] = "截辎：你可以令一名角色摸一张牌",

  ["$wzzz__jiezi1"] = "因粮于敌，故军食可足也。",
  ["$wzzz__jiezi2"] = "食敌一钟，当吾二十钟。",
}

jiezi:addEffect(fk.EventPhaseSkipped, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiezi.name) and target ~= player and data.phase == Player.Draw and
      player:usedSkillTimes(jiezi.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__jiezi-choose",
      skill_name = jiezi.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    event:getCostData(self).tos[1]:drawCards(1, jiezi.name)
  end,
})

return jiezi
