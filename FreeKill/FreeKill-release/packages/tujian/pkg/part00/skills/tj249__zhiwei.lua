-- General: 陆郁生 (tj249__luyusheng)
-- Skill: 至微 (tj249__zhiwei)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhiwei.lua (GPL-3.0)
local tj249__zhiwei = fk.CreateSkill {
  name = "tj249__zhiwei",
}

Fk:loadTranslationTable{
  ["tj249__zhiwei"] = "至微",
  [":tj249__zhiwei"] = "游戏开始时，你选择一名其他角色。当其造成伤害后，你摸一张牌；当其受到伤害后，你可以将一张手牌交给其。弃牌阶段结束时，你可以将你本阶段弃置的牌交给其。准备阶段，若场上没有“至微”角色，你可以重新选择一名其他角色。",

  ["#tj249__zhiwei-choose"] = "至微：请选择“至微”角色",
  ["@tj249__zhiwei"] = "至微",
  ["#tj249__zhiwei-give"] = "至微：你可以将一张手牌交给 %dest",
  ["#tj249__zhiwei-invoke"] = "至微：是否将你本阶段弃置的牌交给 %dest ？",
}

tj249__zhiwei:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj249__zhiwei.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#tj249__zhiwei-choose",
      skill_name = tj249__zhiwei.name,
      cancelable = false,
    })[1]
    room:setPlayerMark(player, tj249__zhiwei.name, to.id)
    room:setPlayerMark(player, "@tj249__zhiwei", to.general)
  end,
})

tj249__zhiwei:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj249__zhiwei.name) and player.phase == Player.Start and
      player:getMark(tj249__zhiwei.name) == 0 and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#tj249__zhiwei-choose",
      skill_name = tj249__zhiwei.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(player, tj249__zhiwei.name, to.id)
    room:setPlayerMark(player, "@tj249__zhiwei", to.general)
  end,
})

tj249__zhiwei:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj249__zhiwei.name) and target and player:getMark(tj249__zhiwei.name) == target.id
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@tj249__zhiwei", target.general)
    player:drawCards(1, tj249__zhiwei.name)
  end,
})

tj249__zhiwei:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj249__zhiwei.name) and player:getMark(tj249__zhiwei.name) == target.id and
      not target.dead and not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = tj249__zhiwei.name,
      prompt = "#tj249__zhiwei-give::" .. target.id,
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, {tos = {target}, cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, target, fk.ReasonGive, tj249__zhiwei.name, nil, false, player)
  end,
})

-- cards you discarded during the discard phase that are still in the discard pile
local function getZhiweiDiscards(room, player)
  local cards = {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
    for _, move in ipairs(e.data) do
      if move.from == player and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
            table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
  end, Player.HistoryPhase)
  return cards
end

tj249__zhiwei:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj249__zhiwei.name) and player.phase == Player.Discard and
      player:getMark(tj249__zhiwei.name) ~= 0 then
      local to = player.room:getPlayerById(player:getMark(tj249__zhiwei.name))
      return to and not to.dead and #getZhiweiDiscards(player.room, player) > 0
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:getPlayerById(player:getMark(tj249__zhiwei.name))
    if room:askToSkillInvoke(player, {
      skill_name = tj249__zhiwei.name,
      prompt = "#tj249__zhiwei-invoke::" .. to.id,
    }) then
      event:setCostData(self, {tos = {to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = getZhiweiDiscards(room, player)
    if #cards > 0 then
      room:moveCards({
        ids = cards,
        to = to,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonGive,
        proposer = player,
        skillName = tj249__zhiwei.name,
        moveVisible = true,
      })
    end
  end,
})

tj249__zhiwei:addEffect(fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    return player:getMark(tj249__zhiwei.name) == target.id
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, tj249__zhiwei.name, 0)
    room:setPlayerMark(player, "@tj249__zhiwei", 0)
  end,
})

tj249__zhiwei:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, tj249__zhiwei.name, 0)
  room:setPlayerMark(player, "@tj249__zhiwei", 0)
end)

-- AI：“至微”角色选体力上限最高的队友（没有队友且必须选时随便选一名）；其受伤后若自己手牌比其多，交一张最不值钱的手牌；
-- 弃牌阶段弃的牌只交给队友。
tj249__zhiwei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets, best = ai:getEnabledTargets(), nil
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and (not best or p.maxHp > best.maxHp) then best = p end
    end
    if best then return { best }, 1 end
    if not ai.data[3] and #targets > 0 then return { targets[1] }, 0 end
    return {}, 0
  end,
})
tj249__zhiwei:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    if not to or not ai:isFriend(to) or ai.player:getHandcardNum() <= to:getHandcardNum() then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
tj249__zhiwei:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})

return tj249__zhiwei
