local meibu = fk.CreateSkill{
  name = "mini__meibu",
  related_skills = { "mini__zhixi" },
}

Fk:loadTranslationTable{
  ["mini__meibu"] = "魅步",
  [":mini__meibu"] = "其他角色的出牌阶段开始时，若你在其攻击范围内，你可以弃置一张牌，令其本回合视为拥有〖止息〗。"..
  "其本回合因〖止息〗弃置牌后，你获得之。",

  ["#mini__meibu-invoke"] = "魅步：是否弃一张牌，令 %dest 本回合获得“止息”？",
  ["@@mini__meibu_src-turn"] = "魅步",

  ["$mini__meibu1"] = "既是不情之请，那就恕难从命啦。",
  ["$mini__meibu2"] = "臣服于我的魅力之下吧。",
}

meibu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(meibu.name) and target.phase == Player.Play and
      target:inMyAttackRange(player) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = meibu.name,
      prompt = "#mini__meibu-invoke::"..target.id,
      cancelable = true,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, {tos = {target}, cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = Fk:getCardById(event:getCostData(self).cards[1])
    room:setPlayerMark(player, "@@mini__meibu_src-turn", 1)
    room:throwCard(card, meibu.name, player, player)
    if target.dead then return end
    room:setPlayerMark(target, "mini__meibu-turn", 1)
    room:handleAddLoseSkills(target, "mini__zhixi")
    room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
      room:handleAddLoseSkills(target, "-mini__zhixi")
    end)
  end,
})

meibu:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:getMark("@@mini__meibu_src-turn") > 0 then
      for _, move in ipairs(data) do
        if move.skillName == "mini__zhixi" then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player.room.discard_pile, info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.skillName == "mini__zhixi" then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, meibu.name, nil, true, player)
  end,
})

return meibu
