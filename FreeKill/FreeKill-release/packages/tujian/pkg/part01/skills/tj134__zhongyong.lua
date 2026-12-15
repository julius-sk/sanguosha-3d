-- General: tj134__zhoucang (周仓)  Skill: tj134__zhongyong (忠勇)
-- adapted from tenyear/pkg/tenyear_ex/skills/zhongyong.lua (GPL-3.0)
local zhongyong = fk.CreateSkill {
  name = "tj134__zhongyong",
}

Fk:loadTranslationTable{
  ["tj134__zhongyong"] = "忠勇",
  [":tj134__zhongyong"] = "当你对其他角色使用【杀】结算结束后，你可以将此【杀】和目标角色使用的【闪】交给另一名其他角色，然后若你交给其获得的牌中包含：红色牌，其可以对你攻击范围内的一名角色使用一张【杀】；黑色牌，其摸一张牌。",

  ["#tj134__zhongyong-choose"] = "忠勇：你可以将此【杀】和响应的【闪】交给另一名角色",
  ["#tj134__zhongyong-slash"] = "忠勇：你可以对 %dest 攻击范围内一名角色使用一张【杀】",

}

zhongyong:addEffect(fk.CardUseFinished, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(zhongyong.name) and data.card.trueName == "slash" and
      table.find(data.tos, function(p) return p ~= player end) then
      local ids = player.room:getSubcardsByRule(data.card, { Card.Processing })
      if data.cardsResponded then
        for _, c in ipairs(data.cardsResponded) do
          table.insertTableIfNeed(ids, player.room:getSubcardsByRule(c, { Card.DiscardPile }))
        end
      end
      if #ids > 0 and
        table.find(player.room:getOtherPlayers(player, false), function (p)
          return not table.contains(data.tos, p)
        end) then
        event:setCostData(self, {cards = ids})
        return true
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not table.contains(data.tos, p)
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj134__zhongyong-choose",
      skill_name = zhongyong.name
    })
    if #to > 0 then
      event:setCostData(self, {tos = to, cards = event:getCostData(self).cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local ids = event:getCostData(self).cards
    room:moveCardTo(ids, Card.PlayerHand, to, fk.ReasonGive, zhongyong.name, nil, true, player)
    if to.dead then return end
    if table.find(ids, function(id)
      return Fk:getCardById(id).color == Card.Black
    end) then
      to:drawCards(1, zhongyong.name)
    end
    if to.dead or player.dead then return end
    if table.find(ids, function(id)
      return Fk:getCardById(id).color == Card.Red
    end) then
      local targets = table.filter(room.alive_players, function(p)
        return player:inMyAttackRange(p) and to ~= p
      end)
      if #targets == 0 then return end
      local use = room:askToUseCard(to, {
        skill_name = zhongyong.name,
        pattern = "slash",
        prompt = "#tj134__zhongyong-slash::"..player.id,
        cancelable = true,
        extra_data = {
          bypass_distances = true,
          bypass_times = true,
          exclusive_targets = table.map(targets, Util.IdMapper),
        }
      })
      if use then
        use.extraUse = true
        room:useCard(use)
      end
    end
  end,
})

-- AI: hand the slash/jink to the teammate who benefits most (never to an enemy)
zhongyong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:drawCards(p, 2, self.skill_name)
        end)
        if v > best_val then best, best_val = p, v end
      end
    end
    if not best then return {}, 0 end
    return { best }, best_val
  end,
})

return zhongyong
