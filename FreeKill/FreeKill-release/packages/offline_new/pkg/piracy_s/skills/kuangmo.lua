local kuangmo = fk.CreateSkill{
  name = "ofl__kuangmo",
}

Fk:loadTranslationTable{
  ["ofl__kuangmo"] = "狂魔",
  [":ofl__kuangmo"] = "出牌阶段，你可以<a href='#RuMoDesc'><font color='red'>入魔</font></a>并选择一名其他角色，你与其成为“狂”角色，"..
  "每回合对彼此首次造成的伤害+1；击败对方后，获得对方所有牌。“狂”角色死亡后，你重新指定。",

  ["#ofl__kuangmo"] = "狂魔：选择一名其他角色，与其成为“狂”角色",
  ["@@ofl__kuangmo"] = "狂",
  ["#ofl__kuangmo-choose"] = "狂魔：重新选择一名其他角色成为“狂”角色",

  ["$ofl__kuangmo1"] = "万般恶业，早已加诸我身。",
  ["$ofl__kuangmo2"] = "凶狂昭扬，何惧天下共伐。",
}

kuangmo:addEffect("active", {
  anim_type = "big",
  prompt = "#ofl__kuangmo",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return not player:hasSkill("#rumo", true)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, cards)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:setPlayerMark(player, "@@ofl__kuangmo", 1)
    room:setPlayerMark(target, "@@ofl__kuangmo", 1)
    room:setPlayerMark(player, "ofl__kuangmo_target", target.id)
    room:handleAddLoseSkills(player, "#rumo", nil, false, true)
  end,
})

kuangmo:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player == target and not player.dead and player.room:getCurrent() and
      (player:getMark("ofl__kuangmo_target") == data.to.id or data.to:getMark("ofl__kuangmo_target") == player.id) then
      local damages = player.room.logic:getEventsOfScope(GameEvent.Damage, 1, function(e)
        local damage = e.data
        return player == damage.from and data.to == damage.to
      end, Player.HistoryTurn)
      return #damages > 0 and damages[1] == player.room.logic:getCurrentEvent()
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

kuangmo:addEffect(fk.Death, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player == target then
      return data.killer and player:getMark("ofl__kuangmo_target") == data.killer.id
    else
      return not player.dead and player:getMark("ofl__kuangmo_target") == target.id
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { player.room:getPlayerById(player:getMark("ofl__kuangmo_target")) } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    local winner = nil
    if player == target then
      winner = event:getCostData(self).tos[1]
      cards = player:getCardIds("he")
    elseif data.killer == player then
      winner = player
      cards = target:getCardIds("he")
    end
    if winner and #cards > 0 then
      room:obtainCard(winner, cards, false, fk.ReasonJustMove, winner, kuangmo.name)
    end
    if player ~= target then
      local tos = room:getOtherPlayers(player, false)
      if #tos > 0 then
        tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = tos,
          skill_name = kuangmo.name,
          prompt = "#ofl__kuangmo-choose",
          cancelable = false,
        })
        room:setPlayerMark(tos[1], "@@ofl__kuangmo", 1)
        room:setPlayerMark(player, "ofl__kuangmo_target", tos[1].id)
      end
    end
  end,
})

kuangmo:addLoseEffect(function (self, player, is_death)
  local room = player.room
  if player:getMark("ofl__kuangmo_target") ~= 0 then
    local to = room:getPlayerById(player:getMark("ofl__kuangmo_target"))
    room:setPlayerMark(player, "ofl__kuangmo_target", 0)
    if to and not to.dead then
      if table.every(room.alive_players, function (p)
        return p:getMark("ofl__kuangmo_target") ~= to.id
      end) then
        room:setPlayerMark(to, "@@ofl__kuangmo", 0)
      end
    end
  end
end)

return kuangmo
