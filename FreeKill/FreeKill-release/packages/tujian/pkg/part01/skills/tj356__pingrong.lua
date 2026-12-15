-- General: tj356__qicaocao (起曹操)  Skill: tj356__pingrong (平戎)
-- adapted from jsrg/pkg/beginning/skills/pingrong.lua (GPL-3.0)
local tj356__pingrong = fk.CreateSkill {
  name = "tj356__pingrong",
}

Fk:loadTranslationTable{
  ["tj356__pingrong"] = "平戎",
  [":tj356__pingrong"] = "每轮限一次，每名角色的回合结束时，你可以选择一名有“猎”的角色并移去其“猎”。然后于此回合结束后你执行一个额外的回合，该回合结束时，若你于该回合未造成过伤害，则你失去1点体力。",

  ["#tj356__pingrong-choose"] = "平戎：你可以移去一名角色的“猎”标记，获得一个额外回合",

}

tj356__pingrong:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj356__pingrong.name) and
      player:usedSkillTimes(tj356__pingrong.name, Player.HistoryRound) == 0 and
      table.find(player.room.alive_players, function (p)
        return p:getMark("@@tj356__lie") > 0
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return p:getMark("@@tj356__lie") > 0
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj356__pingrong-choose",
      skill_name = tj356__pingrong.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(to, "@@tj356__lie", 0)
    player:gainAnExtraTurn(true, tj356__pingrong.name)
  end,
})

tj356__pingrong:addEffect(fk.TurnEnd, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead and
      #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player
      end, Player.HistoryTurn) == 0 then
      local turn_event = player.room.logic:getCurrentEvent():findParent(GameEvent.Turn, true)
      return turn_event and turn_event.data.reason == tj356__pingrong.name and turn_event.data.who == player
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, 1, tj356__pingrong.name)
  end,
})

-- AI: take the extra turn unless the 1-hp penalty (no damage dealt in it) could kill me
tj356__pingrong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if ai.player.hp < 2 then return {}, 0 end
    local targets = ai:getEnabledTargets()
    return { table.find(targets, function(p) return ai:isEnemy(p) end) or targets[1] }, 1
  end,
})

return tj356__pingrong
