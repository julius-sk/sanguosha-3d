-- General: 马良 (tj144__maliang) / Skill: 纳蛮
-- adapted from sp/pkg/sp/skills/naman.lua (discard clause and target transfer are original)
local naman = fk.CreateSkill {
  name = "tj144__naman",
}

Fk:loadTranslationTable{
  ["tj144__naman"] = "纳蛮",
  [":tj144__naman"] = "每当其他角色打出或弃置的【杀】进入弃牌堆时，你可以获得之。当一名其他角色成为【杀】的目标时，如果你在此杀的攻击范围以内，你可以弃置一张牌将此【杀】的目标转移给你。",

  ["#tj144__naman-invoke"] = "纳蛮：你可以获得其他角色打出或弃置的【杀】",
  ["#tj144__naman-transfer"] = "纳蛮：你可以弃置一张牌，将 %src 对 %dest 使用的%arg转移给你",
}

-- slashes played (responded) by other players
naman:addEffect(fk.CardRespondFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(naman.name) and data.card.trueName == "slash" and data.from ~= player and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = naman.name,
      prompt = "#tj144__naman-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, naman.name)
  end,
})

-- slashes discarded by other players
local function discardedSlashes(player, data)
  local room = player.room
  local ids = {}
  for _, move in ipairs(data) do
    if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonDiscard and
      move.from and move.from ~= player then
      for _, info in ipairs(move.moveInfo) do
        if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
          Fk:getCardById(info.cardId).trueName == "slash" and
          table.contains(room.discard_pile, info.cardId) then
          table.insertIfNeed(ids, info.cardId)
        end
      end
    end
  end
  return ids
end

naman:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(naman.name) and #discardedSlashes(player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = naman.name,
      prompt = "#tj144__naman-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local ids = discardedSlashes(player, data)
    if #ids > 0 then
      player.room:obtainCard(player, ids, true, fk.ReasonJustMove, player, naman.name)
    end
  end,
})

-- transfer a slash aimed at another player to yourself
naman:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(naman.name) and target ~= player and data.card.trueName == "slash" and
      data.from ~= player and not data.from.dead and
      not table.contains(data.use.tos, player) and
      data.from:inMyAttackRange(player) and not player:isNude() and
      not data.from:isProhibited(player, data.card)
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = naman.name,
      prompt = "#tj144__naman-transfer:"..data.from.id..":"..target.id..":"..data.card:toLogString(),
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards, tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, naman.name, player, player)
    if data:cancelCurrentTarget() then
      data:addTarget(player)
    end
  end,
})

-- AI: always pick up the slashes
naman:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

-- AI: take an enemy's slash aimed at a weaker friend (lower hp, or no more hp than you while you hold a 闪)
naman:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name or not ai.data[2] then return nil end
    local parts = ai.data[2]:split(":")
    local from, to = ai.room:getPlayerById(tonumber(parts[2])), ai.room:getPlayerById(tonumber(parts[3]))
    if not (from and to and ai:isFriend(to) and not ai:isFriend(from)) then return {}, 0 end
    local me = ai.player
    local hasJink = table.find(me:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "jink" end)
    if not (to.hp < me.hp or (to.hp <= me.hp and hasJink) or (to.role == "lord" and me.hp > 1)) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "jink" end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return naman
