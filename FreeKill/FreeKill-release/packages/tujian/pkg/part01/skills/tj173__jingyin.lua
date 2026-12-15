-- General: tj173__liutan (柳婒)  Skill: tj173__jingyin (经音)
-- original
local skill = fk.CreateSkill {
  name = "tj173__jingyin",
}

Fk:loadTranslationTable{
  ["tj173__jingyin"] = "经音",
  [":tj173__jingyin"] = "每回合限一次，当一名角色于其回合外使用的【杀】进入弃牌堆后，你可以令另一名角色获得此【杀】（其使用此牌无次数限制）。",

  ["#tj173__jingyin-choose"] = "经音：你可以令一名角色获得%arg（其使用此牌无次数限制）",
  ["@@tj173__jingyin-inhand"] = "经音",
}

skill:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(skill.name) or player:usedSkillTimes(skill.name, Player.HistoryTurn) > 0 then return end
    local room = player.room
    local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not use_event then return end
    local use = use_event.data
    if use.card.trueName ~= "slash" or room.current == use.from then return end
    local ids = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonUse then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(Card:getIdList(use.card), info.cardId) and
            room:getCardArea(info.cardId) == Card.DiscardPile then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
    if #ids > 0 then
      event:setCostData(self, { cards = ids, extra_data = use.from })
      return true
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local user = dat.extra_data
    local targets = table.filter(room.alive_players, function(p) return p ~= user end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = skill.name,
      prompt = "#tj173__jingyin-choose:::" .. Fk:getCardById(dat.cards[1]):toLogString(),
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos, cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1]
    local ids = table.filter(dat.cards, function(id) return room:getCardArea(id) == Card.DiscardPile end)
    if #ids == 0 or to.dead then return end
    room:moveCardTo(ids, Card.PlayerHand, to, fk.ReasonJustMove, skill.name, nil, true, player,
      "@@tj173__jingyin-inhand")
  end,
})

skill:addEffect("targetmod", {
  bypass_times = function(self, player, skill_, scope, card)
    return card and card:getMark("@@tj173__jingyin-inhand") > 0
  end,
})

skill:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card:getMark("@@tj173__jingyin-inhand") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- AI: give the slash to a teammate (self included), preferring the one with fewest hand cards
skill:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

return skill
