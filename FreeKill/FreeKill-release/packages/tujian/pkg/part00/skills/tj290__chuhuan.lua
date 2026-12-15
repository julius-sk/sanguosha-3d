-- General: 何太后 (tj290__hetaihou)
-- Skill: 除患 (tj290__chuhuan)
-- original
local chuhuan = fk.CreateSkill {
  name = "tj290__chuhuan",
}

Fk:loadTranslationTable{
  ["tj290__chuhuan"] = "除患",
  [":tj290__chuhuan"] = "你的黑色牌可以当做毒【杀】使用。一名角色的出牌阶段结束时，若此阶段有【酒】进入弃牌堆，你可以获得一名角色的一张牌，然后你可以使用一张【杀】（无距离限制）。",

  ["#tj290__chuhuan"] = "除患：你可以将一张黑色牌当毒【杀】使用",
  ["#tj290__chuhuan-choose"] = "除患：你可以获得一名角色的一张牌，然后可以使用一张【杀】",
  ["#tj290__chuhuan-slash"] = "除患：你可以使用一张【杀】（无距离限制）",
}

-- 毒【杀】 = tj_poison__slash (packages/tujian/pkg/cards), per the user's 2026-12-11 ruling; falls back to a normal Slash if missing.
local function poisonSlashName()
  return Fk.all_card_types["tj_poison__slash"] and "tj_poison__slash" or "slash"
end

chuhuan:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#tj290__chuhuan",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).color == Card.Black
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard(poisonSlashName())
    card.skillName = chuhuan.name
    card:addSubcard(cards[1])
    return card
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
})

chuhuan:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(chuhuan.name) and target.phase == Player.Play then
      local room = player.room
      if not table.find(room.alive_players, function (p)
        return p ~= player and not p:isNude()
      end) then return false end
      return #room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId, true).trueName == "analeptic" then
                return true
              end
            end
          end
        end
      end, Player.HistoryPhase) > 0
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = table.filter(room.alive_players, function (p)
        return p ~= player and not p:isNude()
      end),
      skill_name = chuhuan.name,
      prompt = "#tj290__chuhuan-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    if to.dead or to:isNude() then return end
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = chuhuan.name,
    })
    if not id then return end
    room:obtainCard(player, id, false, fk.ReasonPrey, player, chuhuan.name)
    if player.dead then return end
    local use = room:askToUseCard(player, {
      skill_name = chuhuan.name,
      pattern = "slash",
      prompt = "#tj290__chuhuan-slash",
      cancelable = true,
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
      },
    })
    if use then
      use.extraUse = true
      room:useCard(use)
    end
  end,
})

-- AI：转化只试最不值钱的两张黑色牌（不转【杀】本身以外的好牌，收益里扣掉牌的保留价值），挑收益最高的目标。
-- 出牌阶段结束时拿牌：选牌最多的敌人（没有就不拿）。
chuhuan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "nullification" end)
    ai:sortCards(cards, "keep_value")
    local best_ret, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = ai.player, tos = targets, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
            if v > best_val then best_ret, best_val = { { id }, targets }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(id, false)
    end
    return best_ret, best_val
  end,
})
chuhuan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return chuhuan
