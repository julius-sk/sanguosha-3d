
local daoren = fk.CreateSkill {
  name = "mobile__daoren",
  tags = { Skill.Compulsory },
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryGame] = 1,
      }
    end
    return ret
  end,
}

Fk:loadTranslationTable{
  ["mobile__daoren"] = "蹈刃",
  [":mobile__daoren"] = "锁定技，每名角色限一次，你首次受到一名角色造成的伤害后，获得一张伤害基数值为X的【杀】（X为此技能发动次数）。",

  ["@mobile__daoren-inhand"] = "蹈刃",

  ["$mobile__daoren1"] = "",
  ["$mobile__daoren2"] = "",
}

daoren:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(daoren.name) and data.from and
      daoren:withinBranchTimesLimit(player, tostring(data.from.id), Player.HistoryGame) then
      local damage_events = player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == data.from and e.data.to == player
      end, Player.HistoryGame)
      if #damage_events == 1 and damage_events[1].data == data then
        return true
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { history_branch = tostring(data.from.id) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:getCardsFromPileByRule("slash")
    if #card == 0 then
      card = room:getCardsFromPileByRule("slash", 1, "discardPile")
    end
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, daoren.name, nil, false, player,
        { "@mobile__daoren-inhand", player:usedSkillTimes(daoren.name, Player.HistoryGame) })
    end
  end,
})

daoren:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and
      data.card.trueName == "slash" and data.card:getMark("@mobile__daoren-inhand") > 1
  end,
  on_refresh = function (self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + data.card:getMark("@mobile__daoren-inhand") - 1
  end,
})

return daoren
