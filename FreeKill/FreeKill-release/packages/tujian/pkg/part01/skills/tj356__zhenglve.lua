-- General: tj356__qicaocao (起曹操)  Skill: tj356__zhenglve (政略)
-- adapted from jsrg/pkg/beginning/skills/zhenglue.lua (GPL-3.0)
local tj356__zhenglve = fk.CreateSkill {
  name = "tj356__zhenglve",
}

Fk:loadTranslationTable{
  ["tj356__zhenglve"] = "政略",
  [":tj356__zhenglve"] = "主公角色的回合结束后，你可以摸一张牌，然后令一名没有“猎”标记的角色获得“猎”若其本回合没有造成过伤害，则改为令两名没有“猎”的角色获得“猎”：你对有“猎”的角色使用牌无距离和次数限制；每名角色的回合限一次，当你对有“猎”的角色造成伤害后，你可以摸一张牌并获得造此成伤害的牌。",

  ["#tj356__zhenglve-choose"] = "政略：令至多%arg名角色获得“猎”标记",
  ["#tj356__zhenglve1-invoke"] = "政略：是否摸一张牌并令角色获得“猎”？",
  ["#tj356__zhenglve2-invoke"] = "政略：你可以摸一张牌并获得造成伤害的牌",
  ["@@tj356__lie"] = "猎",

}

tj356__zhenglve:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target.role == "lord" and player:hasSkill(tj356__zhenglve.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj356__zhenglve.name,
      prompt = "#tj356__zhenglve1-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:drawCards(1, tj356__zhenglve.name)
    if player.dead then return end
    local targets = table.filter(room.alive_players, function(p)
      return p:getMark("@@tj356__lie") == 0
    end)
    if #targets == 0 then return end
    local x = 1
    if #targets > 1 and #player.room.logic:getActualDamageEvents(1, function (e)
      return e.data.from == target
    end, Player.HistoryTurn) == 0 then
      x = 2
    end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = x,
      prompt = "#tj356__zhenglve-choose:::"..x,
      skill_name = tj356__zhenglve.name,
      cancelable = false,
    })
    for _, to in ipairs(tos) do
      room:setPlayerMark(to, "@@tj356__lie", 1)
    end
  end,
})
tj356__zhenglve:addEffect(fk.Damage, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj356__zhenglve.name) and data.to:getMark("@@tj356__lie") > 0 and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj356__zhenglve.name,
      prompt = "#tj356__zhenglve2-invoke",
    })
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:drawCards(1, tj356__zhenglve.name)
    if player.dead then return end
    if data.card and room:getCardArea(data.card) == Card.Processing then
      room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, tj356__zhenglve.name, nil, true, player)
    end
  end,
})

tj356__zhenglve:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and player:hasSkill(tj356__zhenglve.name) and to and to:getMark("@@tj356__lie") > 0
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and player:hasSkill(tj356__zhenglve.name) and to and to:getMark("@@tj356__lie") > 0
  end,
})

tj356__zhenglve:addLoseEffect(function (self, player, is_death)
  local room = player.room
  if not table.find(room.alive_players, function(p)
    return p:hasSkill(tj356__zhenglve.name, true)
  end) then
    for _, p in ipairs(room.alive_players) do
      room:setPlayerMark(p, "@@tj356__lie", 0)
    end
  end
end)

-- AI: both prompts are pure gain (draw 1 / draw 1 + take the card). Marks go on enemies (healthiest first
-- does not matter; any enemy without the mark); a friend only when no enemy is left (choice is forced).
tj356__zhenglve:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj356__zhenglve:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local num = ai.data[4].num or 1
    local targets = ai:getEnabledTargets()
    local ret = table.filter(targets, function(p) return ai:isEnemy(p) end)
    ret = table.slice(ret, 1, num + 1)
    if #ret == 0 then ret = { targets[1] } end
    return ret, 1
  end,
})

return tj356__zhenglve
