-- General: tj330__tangji (唐姬)  Skill: tj330__kangge (抗歌)
-- adapted from tenyear/tenyear_huicui/skills/kangge.lua
local kangge = fk.CreateSkill{
  name = "tj330__kangge",
}

Fk:loadTranslationTable{
  ["tj330__kangge"] = "抗歌",
  [":tj330__kangge"] = "游戏开始时，你秘密选择一名其他角色，当该角色于其回合外获得牌时，你摸等量的牌；每轮各限一次，当该角色/你进入濒死状态时，你/其可令对方将体力回复至1点并交换一张牌。",

  ["#tj330__kangge-choose"] = "抗歌：请秘密选择一名其他角色作为“抗歌”角色",
  ["#tj330__kangge-recover"] = "抗歌：是否令 %dest 将体力回复至1点，然后与其交换一张牌？",
  ["#tj330__kangge-swap"] = "抗歌：选择一张牌与 %dest 交换",
}

-- the "抗歌" target is stored in a hidden mark (no "@" prefix) on the skill owner
local function swapOneCard(room, a, b)
  if a.dead or b.dead or a:isNude() or b:isNude() then return end
  local function choose(from, to)
    local cards = room:askToCards(from, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = kangge.name,
      cancelable = false,
      prompt = "#tj330__kangge-swap::" .. to.id,
    })
    if #cards == 0 then
      cards = { from:getCardIds("he")[1] }
    end
    return cards
  end
  local c1 = choose(a, b)
  local c2 = choose(b, a)
  room:moveCards({
    ids = c1,
    from = a,
    to = b,
    toArea = Card.PlayerHand,
    moveReason = fk.ReasonExchange,
    proposer = a,
    skillName = kangge.name,
    moveVisible = false,
  }, {
    ids = c2,
    from = b,
    to = a,
    toArea = Card.PlayerHand,
    moveReason = fk.ReasonExchange,
    proposer = a,
    skillName = kangge.name,
    moveVisible = false,
  })
end

kangge:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(kangge.name) and player:getMark(kangge.name) == 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local others = room:getOtherPlayers(player, false)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = others,
      prompt = "#tj330__kangge-choose",
      skill_name = kangge.name,
      cancelable = false,
      no_indicate = true,
    })[1] or others[1]
    room:setPlayerMark(player, kangge.name, to.id)
  end,
})

kangge:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(kangge.name) and player:getMark(kangge.name) ~= 0 then
      for _, move in ipairs(data) do
        if move.to and move.to.id == player:getMark(kangge.name) and move.toArea == Card.PlayerHand and
          player.room.current ~= move.to and not move.to.dead then
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = 0
    for _, move in ipairs(data) do
      if move.to and move.to.id == player:getMark(kangge.name) and move.toArea == Card.PlayerHand then
        n = n + #move.moveInfo
      end
    end
    if n > 0 then
      player:drawCards(n, kangge.name)
    end
  end,
})

kangge:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(kangge.name) or player:getMark(kangge.name) == 0 then return false end
    local room = player.room
    local to = room:getPlayerById(player:getMark(kangge.name))
    if to == nil or to.dead then return false end
    if target == to then
      return player:getMark("tj330__kangge_other-round") == 0
    elseif target == player then
      return player:getMark("tj330__kangge_self-round") == 0
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:getPlayerById(player:getMark(kangge.name))
    -- the one who decides is the non-dying one of the pair
    local decider = (target == player) and to or player
    if room:askToSkillInvoke(decider, {
      skill_name = kangge.name,
      prompt = "#tj330__kangge-recover::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target }, decider = decider })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local decider = event:getCostData(self).decider
    if target == player then
      room:setPlayerMark(player, "tj330__kangge_self-round", 1)
    else
      room:setPlayerMark(player, "tj330__kangge_other-round", 1)
    end
    if target.hp < 1 then
      room:recover{
        who = target,
        num = 1 - target.hp,
        recoverBy = decider,
        skillName = kangge.name,
      }
    end
    swapOneCard(room, decider, target)
  end,
})

-- 游戏开始选一名友方（没有友方才选别人）
kangge:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local to = table.find(targets, function(p) return ai:isFriend(p) end) or targets[1]
    if not to then return {}, 0 end
    return { to }, 1
  end,
})
-- 濒死救援：只救友方
kangge:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber(((ai.data[2] or ""):split(":"))[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})
-- 交换：交出最不值钱的牌
kangge:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 0
  end,
})

return kangge
