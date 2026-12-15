
local pindi = fk.CreateSkill{
  name = "m_shi__dingpin",
}

Fk:loadTranslationTable{
  ["m_shi__dingpin"] = "定品",
  [":m_shi__dingpin"] = "每轮限一次，一个回合结束时，你可以令本回合失去牌最多的一名角色摸两张牌。",

  ["#m_shi__dingpin-choose"] = "定品：你可以令一名角色摸两张牌",

  ["$m_shi__dingpin1"] = "依行状定材，附以家世为考，则官品自定。",
  ["$m_shi__dingpin2"] = "举州士中正定品，进贤才俱于殿前。",
}

pindi:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(pindi.name) and target.phase == Player.Finish and
      player:usedSkillTimes(pindi.name, Player.HistoryRound) == 0 then
      local count = {}
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.from and move.to ~= move.from then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerEquip then
                count[move.from] = (count[move.from] or 0) + 1
              elseif info.fromArea == Card.PlayerHand and
                not (move.moveReason == fk.ReasonUse and info.beforeCard.type == Card.TypeEquip) then
                count[move.from] = (count[move.from] or 0) + 1
              end
            end
          end
        end
      end, Player.HistoryTurn)
      local max = 0
      for _, n in pairs(count) do
        max = math.max(max, n)
      end
      local targets = player.room:getAlivePlayers(false)
      if max > 0 then
        targets = {}
        for p, n in pairs(count) do
          if n == max and not p.dead then
            table.insert(targets, p)
          end
        end
      end
      if #targets > 0 then
        event:setCostData(self, { extra_data = targets })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = pindi.name,
      min_num = 1,
      max_num = 1,
      targets = event:getCostData(self).extra_data,
      prompt = "#m_shi__dingpin-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    event:getCostData(self).tos[1]:drawCards(2, pindi.name)
  end,
})

return pindi
