
local meixin = fk.CreateSkill {
  name = "meixin",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["meixin"] = "魅心",
  [":meixin"] = "<a href='ctzy__confront'>对弈技</a>，出牌阶段限一次，你可以弃置所有手牌，令对手所有不同标签的技能失效直到其回合结束。",

  ["#meixin"] = "魅心：弃置所有手牌，令对手所有非对弈技失效直到其回合结束",
  ["@@meixin"] = "魅心",
}

meixin:addEffect("active", {
  anim_type = "control",
  card_num = 0,
  target_num = 0,
  prompt = "#meixin",
  can_use = function(self, player)
    return #Fk:currentRoom().alive_players == 2 and
      player:usedSkillTimes(meixin.name, Player.HistoryPhase) == 0 and
      table.find(player:getCardIds("h"), function(id)
        return not player:prohibitDiscard(id)
      end)
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = { player:getNextAlive() } }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = player:getNextAlive()
    player:throwAllCards("h", meixin.name)
    if target.dead then return end
    room:setPlayerMark(target, "@@meixin", 1)
  end,
})

meixin:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    return from:getMark("@@meixin") > 0 and skill:isPlayerSkill(from) and
      not skill:hasTag("Confront")
  end,
})

meixin:addEffect(fk.TurnEnd, {
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@meixin", 0)
  end,
})

return meixin
