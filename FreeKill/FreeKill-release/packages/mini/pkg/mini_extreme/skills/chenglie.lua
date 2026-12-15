
local chenglie = fk.CreateSkill {
  name = "mini__chenglie",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__chenglie"] = "骋烈",
  [":mini__chenglie"] = "锁定技，你计算与其他角色的距离-X（X为场上体力值不大于你的角色数，且至多为4）。" ..
  "若所有其他角色均在你的攻击范围内，每回合你使用的首张【杀】指定目标后，弃置目标角色一张手牌。",

  ["#mini__chenglie-discard"] = "骋烈：弃置 %dest 一张手牌",

  ["$mini__chenglie1"] = "我的武艺，兄长亦要让三分！",
  ["$mini__chenglie2"] = "九州四方，岂有我不可去之处？",
}

chenglie:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(chenglie.name) and data.card.trueName == "slash" and
      not data.to:isKongcheng() and
      table.every(player.room.alive_players, function(p)
        return player == p or player:inMyAttackRange(p)
      end) then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        return use.from == player and use.card.trueName == "slash"
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].data == data.use
    end
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = data.to,
      flag = "h",
      skill_name = chenglie.name,
      prompt = "#mini__chenglie-discard::" .. data.to.id,
    })
    room:throwCard(id, chenglie.name, data.to, player)
  end,
})

chenglie:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(chenglie.name) then
      return -math.min(#table.filter(Fk:currentRoom().alive_players, function(p)
        return p.hp <= from.hp
      end), 4)
    end
  end,
})

return chenglie
