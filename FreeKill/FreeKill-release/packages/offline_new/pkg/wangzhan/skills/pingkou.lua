
local pingkou = fk.CreateSkill {
  name = "wzzz__pingkou",
}

Fk:loadTranslationTable{
  ["wzzz__pingkou"] = "平寇",
  [":wzzz__pingkou"] = "回合结束时，你可以对至多X名其他角色各造成1点伤害。"..
  "若你选择的角色数小于X，则你获得其中一名角色装备区里的一张牌（X为你本回合跳过的阶段数）。",

  ["#wzzz__pingkou-prey"] = "平寇：获得其中一名角色装备区里的一张牌",

  ["$wzzz__pingkou1"] = "对敌人仁慈，就是对自己残忍。",
  ["$wzzz__pingkou2"] = "反守为攻，直捣黄龙！",
}

pingkou:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pingkou.name) and
      table.find(data.phase_table, function(phase)
        return phase.who == player and phase.skipped
      end) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = #table.filter(data.phase_table, function(phase)
      return phase.who == player and phase.skipped
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = n,
      targets = room:getOtherPlayers(player, false),
      skill_name = pingkou.name,
      prompt = "#pingkou-choose:::" .. n,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos, choice = n })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    for _, p in ipairs(tos) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          skillName = pingkou.name,
        }
      end
    end
    if #tos < event:getCostData(self).choice and not player.dead then
      local targets = table.filter(tos, function(p)
        return #p:getCardIds("e") > 0
      end)
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          prompt = "#wzzz__pingkou-discard",
          skill_name = pingkou.name,
          cancelable = false,
          targets = targets,
        })[1]
        local id = room:askToChooseCard(player, {
          target = to,
          flag = "he",
          skill_name = pingkou.name,
        })
        room:obtainCard(player, id, false, fk.ReasonPrey, player, pingkou.name)
      end
    end
  end,
})

return pingkou
