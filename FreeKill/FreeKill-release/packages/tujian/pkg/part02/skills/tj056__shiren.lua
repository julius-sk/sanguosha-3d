-- General: 王元姬 (tj056__wangyuanji) / Skill: 识人 (tj056__shiren)
-- original
local tj056__shiren = fk.CreateSkill{
  name = "tj056__shiren",
}

Fk:loadTranslationTable{
  ["tj056__shiren"] = "识人",
  [":tj056__shiren"] = "游戏开始时，你选择一名其他角色，你不能响应其使用的牌。你与其每回合首次造成或受到伤害后，你可摸2张牌，然后将这些牌交给一名角色。",

  ["#tj056__shiren-choose"] = "识人：选择一名其他角色，你不能响应其使用的牌；你与其每回合首次造成或受到伤害后，你可以摸两张牌并交给一名角色",
  ["#tj056__shiren-invoke"] = "识人：你可以摸两张牌，然后将这些牌交给一名角色",
  ["#tj056__shiren-give"] = "识人：将这些牌交给一名角色（可以选择自己）",
  ["@@tj056__shiren"] = "识人",
}

-- game start: choose the recorded player
tj056__shiren:addEffect(fk.GameStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj056__shiren.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj056__shiren-choose",
      skill_name = tj056__shiren.name,
      cancelable = false,
    })
    if #tos > 0 then
      event:setCostData(self, {tos = tos})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(player, "tj056__shiren_target", to.id)
    room:addPlayerMark(to, "@@tj056__shiren", 1)
  end,
})

-- you cannot respond to cards used by the recorded player
tj056__shiren:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(tj056__shiren.name) and target and target ~= player and
      player:getMark("tj056__shiren_target") == target.id
  end,
  on_refresh = function(self, event, target, player, data)
    data.disresponsiveList = data.disresponsiveList or {}
    table.insertIfNeed(data.disresponsiveList, player)
  end,
})

local shiren_spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj056__shiren.name) and target and
      (target == player or player:getMark("tj056__shiren_target") == target.id) and
      player:getMark("tj056__shiren_used-turn") == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj056__shiren.name,
      prompt = "#tj056__shiren-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj056__shiren_used-turn", 1)
    local cards = player:drawCards(2, tj056__shiren.name)
    if player.dead then return end
    cards = table.filter(cards, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #cards == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj056__shiren-give",
      skill_name = tj056__shiren.name,
      cancelable = false,
    })
    if #tos > 0 and tos[1] ~= player then
      room:moveCardTo(cards, Card.PlayerHand, tos[1], fk.ReasonGive, tj056__shiren.name, nil, false, player)
    end
  end,
}

tj056__shiren:addEffect(fk.Damage, shiren_spec)
tj056__shiren:addEffect(fk.Damaged, shiren_spec)

tj056__shiren:addLoseEffect(function (self, player, is_death)
  local room = player.room
  local id = player:getMark("tj056__shiren_target")
  if id ~= 0 then
    room:setPlayerMark(player, "tj056__shiren_target", 0)
    local to = room:getPlayerById(id)
    if to then
      room:removePlayerMark(to, "@@tj056__shiren", 1)
    end
  end
end)

-- AI: drawing two is free
tj056__shiren:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- AI: game start -> a friend (you can't respond to their cards; their damage also feeds 识人), else anyone;
--     give step -> the friend (self included) with the fewest hand cards
tj056__shiren:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if (ai.data[2] or ""):startsWith("#tj056__shiren-give") then
      local best
      for _, p in ipairs(targets) do
        if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum() or
          (p == ai.player and p:getHandcardNum() == best:getHandcardNum())) then
          best = p
        end
      end
      return { best or ai.player }, 1
    end
    local pick = table.find(targets, function(p) return ai:isFriend(p) end) or targets[1]
    return pick and { pick } or {}, 1
  end,
})

return tj056__shiren
