
local tianshou = fk.CreateSkill {
  name = "ofl__tianshou",
  tags = { Skill.Compulsory },
  related_skills = { "ofl__huajing" },
}

Fk:loadTranslationTable{
  ["ofl__tianshou"] = "天授",
  [":ofl__tianshou"] = "锁定技，回合结束时，若你本回合造成过伤害，你须选择一名其他角色，其下回合视为拥有〖化境〗。"..
  "其下回合结束时，若其造成了伤害，你摸一张牌，否则令〖化境〗的X-1。",

  ["#ofl__tianshou-choose"] = "天授：选择一名其他角色，其下回合视为拥有“化境”",
}

tianshou:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianshou.name) and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player
      end, Player.HistoryTurn) > 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#ofl__tianshou-choose",
      skill_name = tianshou.name,
      cancelable = false,
    })[1]
    room:addTableMarkIfNeed(to, tianshou.name, player)
  end,
})

tianshou:addEffect(fk.TurnStart, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark(tianshou.name) ~= 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(player:getMark(tianshou.name)) do
      if not p.dead then
        room:setPlayerMark(p, "ofl__tianshou-turn", 1)
      end
    end
    room:setPlayerMark(player, tianshou.name, 0)
    if not player:hasSkill("ofl__huajing") then
      room:handleAddLoseSkills(player, "ofl__huajing")
      room.logic:getCurrentEvent():findParent(GameEvent.Turn, true):addCleaner(function()
        room:handleAddLoseSkills(player, "-ofl__huajing")
      end)
    end
  end,
})

tianshou:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(tianshou.name) and
      player:getMark("ofl__tianshou-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if #room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == target
      end, Player.HistoryTurn) > 0 then
      player:drawCards(1, tianshou.name)
    elseif player:hasSkill("ofl__huajing", true) then
      room:addPlayerMark(player, "ofl__huajing", 1)
    end
  end,
})

return tianshou
