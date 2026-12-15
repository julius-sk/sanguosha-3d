-- General: 神典韦 (tj367__shendianwei) / Skill: 摧决
-- adapted from tenyear/pkg/tenyear_sp/skills/cuijue.lua
local cuijue = fk.CreateSkill {
  name = "tj367__cuijue",
}

Fk:loadTranslationTable{
  ["tj367__cuijue"] = "摧决",
  [":tj367__cuijue"] = "每回合对每名角色限一次，出牌阶段，你可以弃置一张牌，然后对一名攻击范围内距离最远的其他角色造成1点伤害。",

  ["#tj367__cuijue"] = "摧决：弃置一张牌，然后对攻击范围内距离最远且本回合未指定过的角色造成伤害",
  ["#tj367__cuijue-choose"] = "摧决：选择其中一名角色对其造成1点伤害",

}

cuijue:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj367__cuijue",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return not player:isNude()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, cuijue.name, player, player)
    if player.dead then return end
    local targets = table.filter(room.alive_players, function (p)
      return player:inMyAttackRange(p)
    end)
    targets = table.filter(targets, function (p)
      return not table.contains(player:getTableMark("tj367__cuijue-turn"), p.id) and
        table.every(targets, function (q)
          return player:inMyAttackRange(q) and player:distanceTo(p) >= player:distanceTo(q)
        end)
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj367__cuijue-choose",
      skill_name = cuijue.name,
      cancelable = false,
    })[1]
    room:addTableMarkIfNeed(player, "tj367__cuijue-turn", to.id)
    room:damage{
      from = player,
      to = to,
      damage = 1,
      skillName = cuijue.name,
    }
  end,
})

-- the players cuijue would let you choose from right now (same rule as on_use)
local function cuijueTargets(player)
  local targets = table.filter(Fk:currentRoom().alive_players, function (p)
    return player:inMyAttackRange(p)
  end)
  return table.filter(targets, function (p)
    return not table.contains(player:getTableMark("tj367__cuijue-turn"), p.id) and
      table.every(targets, function (q) return player:distanceTo(p) >= player:distanceTo(q) end)
  end)
end

-- AI: discard the cheapest hand card only when an enemy is among the farthest targets
cuijue:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local enemy = table.find(cuijueTargets(player), function(p) return ai:isEnemy(p) end)
    if not enemy then return nil end
    local cards = table.filter(player:getCardIds("h"), function(id) return not player:prohibitDiscard(id) end)
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local v = ai:getBenefitOfEvents(function(logic)
      logic:throwCard({ cards[1] }, self.skill_name, player, player)
      logic:damage { from = player, to = enemy, damage = 1, skillName = self.skill_name }
    end)
    if v <= 0 then return nil end
    return { { cards[1] }, {} }, v
  end,
})

cuijue:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = table.map(ai.data[4].targets, Util.Id2PlayerMapper)
    local to = table.find(targets, function(p) return ai:isEnemy(p) end) or
      table.find(targets, function(p) return not ai:isFriend(p) end) or targets[1]
    return { to }, 1
  end,
})

cuijue:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "tj367__cuijue-turn", 0)
end)

return cuijue
