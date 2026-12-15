-- General: tj178__wenyuan (文鸳)  Skill: tj178__kuichi (匮饬)
-- original
local kuichi = fk.CreateSkill {
  name = "tj178__kuichi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj178__kuichi"] = "匮饬",
  [":tj178__kuichi"] = "锁定技，你回合内的出【杀】次数增加你体力变化的次数，你进入过濒死的回合结束时视为使用本回合进入过弃牌堆的一张伤害牌。",

  ["@tj178__kuichi-turn"] = "匮饬",
  ["#tj178__kuichi-use"] = "匮饬：请视为使用一张本回合进入过弃牌堆的伤害牌",
}

-- count the player's hp changes during his own turn
kuichi:addEffect(fk.HpChanged, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuichi.name, true) and player.room.current == player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj178__kuichi-turn", 1)
  end,
})

kuichi:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card)
    if card and card.trueName == "slash" and scope == Player.HistoryPhase and player:hasSkill(kuichi.name) and
      Fk:currentRoom().current == player then
      return player:getMark("@tj178__kuichi-turn")
    end
  end,
})

-- names of the damage cards that entered the discard pile this turn
local function damageNames(room)
  local names = {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
    for _, move in ipairs(e.data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          local c = Fk:getCardById(info.cardId)
          if c.is_damage_card then
            table.insertIfNeed(names, c.name)
          end
        end
      end
    end
    return false
  end, Player.HistoryTurn)
  return names
end

kuichi:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(kuichi.name) then return false end
    local room = player.room
    if #room.logic:getEventsOfScope(GameEvent.Dying, 1, function(e)
      return e.data.who == player
    end, Player.HistoryTurn) == 0 then return false end
    return #damageNames(room) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local names = table.filter(damageNames(room), function(name)
      local c = Fk:cloneCard(name)
      c.skillName = kuichi.name
      return player:canUse(c, {bypass_times = true})
    end)
    if #names == 0 or player.dead then return end
    room:askToUseVirtualCard(player, {
      name = names,
      skill_name = kuichi.name,
      prompt = "#tj178__kuichi-use",
      cancelable = false,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
    })
  end,
})

kuichi:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj178__kuichi-turn", 0)
end)

return kuichi
