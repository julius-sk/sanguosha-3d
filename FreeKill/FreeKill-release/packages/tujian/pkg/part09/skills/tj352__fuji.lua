-- General: 刘夫人 (tj352__liufuren) / Skill: 缚己
-- adapted from tenyear/pkg/tenyear_huicui/skills/fujil.lua
local fujil = fk.CreateSkill {
  name = "tj352__fuji",
}

Fk:loadTranslationTable {
  ["tj352__fuji"] = "缚己",
  [":tj352__fuji"] = "每轮限一次，其他角色出牌阶段开始时，你可令其观看你的手牌。若如此做，本回合结束时你回复1点体力并摸三张牌，且本轮你成为其他角色使用牌的目标时，你可将所有手牌交给一名其他角色并令此牌无效。",

  ["#tj352__fuji-invoke"] = "缚己：是否令 %dest 观看你的手牌？",
  ["@@tj352__fuji-round"] = "缚己",
  ["#tj352__fuji-give"] = "缚己：你可以交给一名角色所有手牌，令此%arg无效",

}

fujil:addEffect(fk.EventPhaseStart, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(fujil.name) and target.phase == Player.Play and
      not player:isKongcheng() and not target.dead and
      player:usedEffectTimes(fujil.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = fujil.name,
      prompt = "#tj352__fuji-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:viewCards(target, {
      cards = player:getCardIds("h"),
      skill_name = fujil.name,
      prompt = "$ViewCardsFrom:"..player.id,
    })

    room:setPlayerMark(player, "@@tj352__fuji-round", 1)
    room:setPlayerMark(player, "tj352__fuji_used-turn", 1)
  end,
})

fujil:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and data.from ~= player and
      player:getMark("@@tj352__fuji-round") > 0 and
      not player:isKongcheng() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj352__fuji-give:::"..data.card:toLogString(),
      skill_name = fujil.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:moveCardTo(player:getCardIds("h"), Card.PlayerHand, event:getCostData(self).tos[1], fk.ReasonGive, fujil.name, nil, false, player)
    data.use.nullifiedTargets = table.simpleClone(room.players)
  end,
})

fujil:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return player:getMark("tj352__fuji_used-turn") > 0 and player:isAlive()
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = fujil.name,
    }
    if not player.dead then
      player:drawCards(3, fujil.name)
    end
  end,
})

-- AI: showing my hand only costs information and pays recover 1 + draw 3, so always.
fujil:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- AI: when an enemy's harmful card targets me and my hand is small (or I'm low), pass the hand to the
-- friend with the fewest cards and void the card.
fujil:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local me = ai.player
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e or ai:isFriend(e.data.from) then return {}, 0 end
    -- (simulating the card being used breaks the engine; judge by its type)
    local c = e.data.card
    local harmful = c.is_damage_card or table.contains({ "dismantlement", "snatch" }, c.trueName)
    if not harmful or (me:getHandcardNum() > 2 and me.hp > 2) then return {}, 0 end
    local pick
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not pick or p:getHandcardNum() < pick:getHandcardNum()) then pick = p end
    end
    return pick and { pick } or {}, 1
  end,
})

return fujil
