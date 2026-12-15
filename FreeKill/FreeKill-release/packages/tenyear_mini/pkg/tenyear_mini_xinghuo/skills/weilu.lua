
local weilu = fk.CreateSkill {
  name = "ty_m__weilu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__weilu"] = "威虏",
  [":ty_m__weilu"] = "锁定技，当你受到其他角色造成的伤害后，该角色于你的下个出牌阶段开始时失去体力直到仅剩1点体力，"..
  "且你此回合首次使用牌指定该角色为目标后可以弃置该角色一张牌，其于你的回合结束时回复因此失去的体力。",

  ["@@ty_m__weilu"] = "威虏",
  ["#ty_m__weilu-invoke"] = "威虏：你可以弃置 %dest 一张牌",

  ["$ty_m__weilu1"] = "贼人势大，需从长计议。",
  ["$ty_m__weilu2"] = "时机未到，先行撤退。",
}

weilu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(weilu.name) and
      data.from and not data.from.dead and data.from ~= player
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.from } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(data.from, "@@ty_m__weilu", player.id)
    room:addTableMarkIfNeed(data.from, "ty_m__weilu-turn", player.id)
  end,
})

weilu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return table.contains(p:getTableMark("@@ty_m__weilu"), player.id) and
          not table.contains(p:getTableMark("ty_m__weilu-turn"), player.id)
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(player.room:getOtherPlayers(player), function (p)
      return table.contains(p:getTableMark("@@ty_m__weilu"), player.id) and
        not table.contains(p:getTableMark("ty_m__weilu-turn"), player.id)
    end)
    for _, p in ipairs(targets) do
      if not p.dead and table.contains(p:getTableMark("@@ty_m__weilu"), player.id) then
        room:removeTableMark(p, "@@ty_m__weilu", player.id)
        room:setPlayerMark(p, "ty_m__weilu_invoke-turn", player)
        local n = p.hp - 1
        if n > 0 then
          room:loseHp(p, n, weilu.name)
          room:setPlayerMark(p, "ty_m__weilu_record-turn", n)
        end
      end
    end
  end,
})

weilu:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(weilu.name) and
      data.to:getMark("ty_m__weilu_invoke-turn") == player and
      not data.to:isNude() then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        return e.data.from == player and table.contains(e.data.tos, data.to)
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].id == player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true).id
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = weilu.name,
      prompt = "#ty_m__weilu-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = data.to,
      flag = "he",
      skill_name = weilu.name,
    })
    room:throwCard(card, weilu.name, data.to, player)
  end,
})

weilu:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("ty_m__weilu_record-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = player:getMark("ty_m__weilu_record-turn"),
      skillName = weilu.name,
    }
  end,

  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and
      table.find(player.room.alive_players, function (p)
        return table.contains(p:getTableMark("@@ty_m__weilu"), player.id) and
          not table.contains(p:getTableMark("ty_m__weilu-turn"), player.id)
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if table.contains(p:getTableMark("@@ty_m__weilu"), player.id) and
        not table.contains(p:getTableMark("ty_m__weilu-turn"), player.id) then
        room:removeTableMark(p, "@@ty_m__weilu", player.id)
      end
    end
  end,
})

weilu:addLoseEffect(function (self, player)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player, false)) do
    room:removeTableMark(p, "@@ty_m__weilu", player.id)
    room:setPlayerMark(p, "ty_m__weilu_record-turn", 0)
  end
end)

return weilu
