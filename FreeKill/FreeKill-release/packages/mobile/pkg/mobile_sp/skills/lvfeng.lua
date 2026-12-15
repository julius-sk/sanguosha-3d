
local lvfeng = fk.CreateSkill {
  name = "lvfeng",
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
  ["lvfeng"] = "履锋",
  [":lvfeng"] = "锁定技，每名角色限一次，你首次对一名角色造成伤害后，获得一张伤害基数值为X的【杀】（X为此技能发动次数）。",

  ["@lvfeng-inhand"] = "履锋",

  ["$lvfeng1"] = "",
  ["$lvfeng2"] = "",
}

lvfeng:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(lvfeng.name) and
      lvfeng:withinBranchTimesLimit(player, tostring(data.to.id), Player.HistoryGame) then
      local damage_events = player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player and e.data.to == data.to
      end, Player.HistoryGame)
      if #damage_events == 1 and damage_events[1].data == data then
        return true
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { history_branch = tostring(data.to.id) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:getCardsFromPileByRule("slash")
    if #card == 0 then
      card = room:getCardsFromPileByRule("slash", 1, "discardPile")
    end
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, lvfeng.name, nil, false, player,
        { "@lvfeng-inhand", player:usedSkillTimes(lvfeng.name, Player.HistoryGame) })
    end
  end,
})

lvfeng:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and
      data.card.trueName == "slash" and data.card:getMark("@lvfeng-inhand") > 1
  end,
  on_refresh = function (self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + data.card:getMark("@lvfeng-inhand") - 1
  end,
})

return lvfeng
