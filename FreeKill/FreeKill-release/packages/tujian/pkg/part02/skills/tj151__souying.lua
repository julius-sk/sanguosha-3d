-- General: 花鬘 (tj151__huaman) / Skill: 薮影 (tj151__souying)
-- adapted from tenyear/pkg/tenyear_huicui/skills/souying.lua (FreeKill community package, GPL-3.0)
local tj151__souying = fk.CreateSkill {
  name = "tj151__souying",
}

Fk:loadTranslationTable{
  ["tj151__souying"] = "薮影",
  [":tj151__souying"] = "每回合限一次，当你使用/被使用牌指定唯一目标后，若使用者本回合已对目标角色使用过牌，你可以弃置一张牌，获得此牌/令此牌对你无效。",

  ["#tj151__souying1-invoke"] = "薮影：你可以弃置一张牌，获得此%arg",
  ["#tj151__souying2-invoke"] = "薮影：你可以弃置一张牌，令此%arg对你无效",

}

tj151__souying:addEffect(fk.TargetSpecified, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj151__souying.name) and not player:isNude() and
      player:usedSkillTimes(tj151__souying.name, Player.HistoryTurn) == 0 and
      data:isOnlyTarget(data.to) then
      local use_events = {}
      if target == player then
        if data.to == player or player.room:getCardArea(data.card) ~= Card.Processing then return end
        use_events = player.room.logic:getEventsByRule(GameEvent.UseCard, 2, function(e)
          local use = e.data
          return use.from == player and table.contains(use.tos, data.to)
        end, nil, Player.HistoryTurn)
      elseif data.to == player then
        use_events = player.room.logic:getEventsByRule(GameEvent.UseCard, 2, function(e)
          local use = e.data
          return use.from == target and table.contains(use.tos, player)
        end, nil, Player.HistoryTurn)
      end
      return #use_events > 1
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local prompt
    if target == player then
      prompt = "#tj151__souying1-invoke:::"..data.card:toLogString()
    else
      prompt = "#tj151__souying2-invoke:::"..data.card:toLogString()
    end
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tj151__souying.name,
      cancelable = true,
      prompt = prompt,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, {cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, tj151__souying.name, player, player)
    player:broadcastSkillInvoke(tj151__souying.name)
    if target == player then
      room:notifySkillInvoked(player, tj151__souying.name, "drawcard")
      if not player.dead and room:getCardArea(data.card) == Card.Processing then
        room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, tj151__souying.name)
      end
    else
      room:notifySkillInvoked(player, tj151__souying.name, "defensive")
      data:setNullified(player)
    end
  end,
})

-- AI: pay my cheapest card (never a peach) to block an enemy's harmful card, or to take back my own non-equip card
tj151__souying:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local use = e and e.data
    if not use then return {}, 0 end
    local card = use.card
    if use.from == ai.player then
      if card.type == Card.TypeEquip then return {}, 0 end
    elseif not (ai:isEnemy(use.from) and (card.is_damage_card or
      table.contains({ "snatch", "dismantlement", "indulgence", "supply_shortage", "fire_attack" }, card.trueName))) then
      return {}, 0
    end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj151__souying
