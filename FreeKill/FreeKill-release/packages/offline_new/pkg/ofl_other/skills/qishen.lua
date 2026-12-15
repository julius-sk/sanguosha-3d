local qishen = fk.CreateSkill {
  name = "qishen",
}

Fk:loadTranslationTable{
  ["qishen"] = "弃身",
  [":qishen"] = "回合结束时，你可以选择至多三名角色，直到你下回合结束：这些角色其他技能失效且造成的伤害+1，然后其中上回合也选择过的角色各摸三张牌。",

  ["#qishen-choose"] = "弃身：选择至多三名角色，这些角色技能失效且造成的伤害+1直到你下回合结束",
  ["@@qishen"] = "弃身",
}

Fk:addTargetTip{
  name = qishen.name,
  target_tip = function(self, player, to_select, selected, selected_cards, card, selectable)
    if not selectable then return end
    if table.contains(player:getTableMark("qishen-turn"), to_select) then
      return "draw3"
    end
  end,
}

qishen:addEffect(fk.TurnEnd, {
  anim_type = "control",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 3,
      prompt = "#qishen-choose",
      skill_name = qishen.name,
      cancelable = true,
      target_tip_name = qishen.name,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    for _, p in ipairs(tos) do
      room:addPlayerMark(p, "@@qishen", 1)
    end
    room:setPlayerMark(player, qishen.name, tos)
    tos = table.filter(tos, function (p)
      return table.contains(player:getTableMark("qishen-turn"), p)
    end)
    for _, p in ipairs(tos) do
      if not p.dead then
        p:drawCards(3, qishen.name)
      end
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark(qishen.name) ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "qishen-turn", player:getMark(qishen.name))
    for _, p in ipairs(player:getMark(qishen.name)) do
      room:removePlayerMark(p, "@@qishen", 1)
    end
    room:setPlayerMark(player, qishen.name, 0)
  end,
})

qishen:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    return from:getMark("@@qishen") > 0 and skill:isPlayerSkill(from) and
      skill:getSkeleton() ~= qishen
  end,
})

qishen:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@@qishen") > 0
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark("@@qishen"))
  end,
})

return qishen
