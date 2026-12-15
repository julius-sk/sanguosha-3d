-- General: 王元姬 (tj056__wangyuanji) / Skill: 扶乱 (tj056__fuluan)
-- original
local tj056__fuluan = fk.CreateSkill {
  name = "tj056__fuluan",
}

Fk:loadTranslationTable{
  ["tj056__fuluan"] = "扶乱",
  [":tj056__fuluan"] = "每当你累计失去5张牌后，你可以随机展示手牌数最多的角色的1张牌，然后选择一项①令一名其他角色获得之；②置于牌堆顶。",

  ["@tj056__fuluan"] = "扶乱",
  ["#tj056__fuluan-invoke"] = "扶乱：你可以随机展示手牌数最多的角色的一张手牌",
  ["#tj056__fuluan-target"] = "扶乱：选择一名手牌数最多的角色，随机展示其一张手牌",
  ["#tj056__fuluan-give"] = "扶乱：令一名其他角色获得%arg，或点“取消”将之置于牌堆顶",
}

tj056__fuluan:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj056__fuluan.name) then
      for _, move in ipairs(data) do
        if move.from == player and not (move.to == player and
          (move.toArea == Card.PlayerHand or move.toArea == Card.PlayerEquip)) then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_trigger = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, move in ipairs(data) do
      if move.from == player and not (move.to == player and
        (move.toArea == Card.PlayerHand or move.toArea == Card.PlayerEquip)) then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
            n = n + 1
          end
        end
      end
    end
    n = n + player:getMark("@tj056__fuluan")
    local times = n // 5
    room:setPlayerMark(player, "@tj056__fuluan", n % 5)
    for _ = 1, times do
      if not player:hasSkill(tj056__fuluan.name) then break end
      event:setSkillData(self, "cancel_cost", false)
      self:doCost(event, target, player, data)
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local max_num = 0
    for _, p in ipairs(room.alive_players) do
      max_num = math.max(max_num, p:getHandcardNum())
    end
    if max_num == 0 then return false end
    local targets = table.filter(room.alive_players, function (p)
      return p:getHandcardNum() == max_num
    end)
    if #targets == 1 then
      if room:askToSkillInvoke(player, {
        skill_name = tj056__fuluan.name,
        prompt = "#tj056__fuluan-invoke",
      }) then
        event:setCostData(self, {tos = targets})
        return true
      end
    else
      local tos = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj056__fuluan-target",
        skill_name = tj056__fuluan.name,
        cancelable = true,
      })
      if #tos > 0 then
        event:setCostData(self, {tos = tos})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    if to.dead or to:isKongcheng() then return end
    local id = table.random(to:getCardIds("h"))
    to:showCards({id})
    if player.dead or to.dead or room:getCardOwner(id) ~= to or room:getCardArea(id) ~= Card.PlayerHand then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p ~= to
    end)
    local tos = {}
    if #targets > 0 then
      tos = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj056__fuluan-give:::"..Fk:getCardById(id):toLogString(),
        skill_name = tj056__fuluan.name,
        cancelable = true,
      })
    end
    if #tos > 0 then
      room:moveCardTo(id, Card.PlayerHand, tos[1], fk.ReasonPrey, tj056__fuluan.name, nil, true, player)
    else
      room:moveCards({
        ids = {id},
        from = to,
        toArea = Card.DrawPile,
        moveReason = fk.ReasonPut,
        skillName = tj056__fuluan.name,
        proposer = player,
        moveVisible = true,
      })
    end
  end,
})

tj056__fuluan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj056__fuluan", 0)
end)

-- AI: only strip a card from an enemy; then hand it to the neediest friend, or (no friend) put it on the pile top
tj056__fuluan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local max_num, holder = 0, nil
    for _, p in ipairs(ai.room.alive_players) do
      if p:getHandcardNum() > max_num then max_num, holder = p:getHandcardNum(), p end
    end
    return holder ~= nil and ai:isEnemy(holder)
  end,
})
tj056__fuluan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if (ai.data[2] or ""):startsWith("#tj056__fuluan-give") then
      local best
      for _, p in ipairs(targets) do
        if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
      end
      return best and { best } or {}, 1
    end
    local enemy = table.find(targets, function(p) return ai:isEnemy(p) end)
    return enemy and { enemy } or {}, 1
  end,
})

return tj056__fuluan
