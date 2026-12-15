-- General: 周宣 (tj061__zhouxuan)
-- Skill: 寤寐 (tj061__wumei)
-- adapted from tenyear/pkg/tenyear_huicui/skills/wumei.lua

local tj061__wumei = fk.CreateSkill {
  name = "tj061__wumei",
}

Fk:loadTranslationTable{
  ["tj061__wumei"] = "寤寐",
  [":tj061__wumei"] = "每轮限一次，回合开始时，你可以选择一名角色并记录全场角色的体力值，然后令其执行一个额外的回合（此额外回合的结束阶段，所有角色将体力调整至你记录的体力值）。",

  ["@@tj061__wumei"] = "寤寐",
  ["#tj061__wumei-choose"] = "寤寐：你可以令一名角色执行一个额外的回合",

}

tj061__wumei:addEffect(fk.BeforeTurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj061__wumei.name) and
      player:usedSkillTimes(tj061__wumei.name, Player.HistoryRound) == 0 and not data.turn_end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj061__wumei-choose",
      skill_name = tj061__wumei.name
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not data.turn_end then
      data.turn_end = true
      player:gainAnExtraTurn(true, data.reason, table.map(data.phase_table, function(e) return e.phase end), data.extra_data)
    end
    local to = event:getCostData(self).tos[1]
    local hp_record = {}
    for _, p in ipairs(room.alive_players) do
      table.insert(hp_record, {p.id, p.hp})
    end
    room:setPlayerMark(to, "@@tj061__wumei", 1)
    to:gainAnExtraTurn(true, tj061__wumei.name, nil, {
      tj061__wumei_source = player,
      tj061__wumei_record = hp_record
    })
  end,
})

tj061__wumei:addEffect(fk.TurnEnd, {
  anim_type = "special",
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and data.reason == tj061__wumei.name and
      data.extra_data and data.extra_data.tj061__wumei_source and data.extra_data.tj061__wumei_record and
      not data.extra_data.tj061__wumei_source.dead
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local hp_record = data.extra_data.tj061__wumei_record
    if type(hp_record) ~= "table" then return false end
    for _, p in ipairs(room:getAlivePlayers()) do
      local p_record = table.find(hp_record, function (sub_record)
        return #sub_record == 2 and sub_record[1] == p.id
      end)
      if p_record then
        p.hp = math.min(p.maxHp, p_record[2])
        room:broadcastProperty(p, "hp")
      end
    end
  end,

  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj061__wumei", 0)
  end,
})

tj061__wumei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    local ret = ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic.benefit = ai:needHelp(p, "h|e")
      end,
    })
    if ret then
      return ret
    else
      return { ai.player }
    end
  end,
})

return tj061__wumei
