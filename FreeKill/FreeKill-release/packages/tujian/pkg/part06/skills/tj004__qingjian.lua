-- General: tj004__mouxiahoudun (谋夏侯惇)  Skill: tj004__qingjian (清俭)
-- adapted from standard_ex/general/skills/qingjian.lua
local qingjian = fk.CreateSkill{
  name = "tj004__qingjian",
}

Fk:loadTranslationTable{
  ["tj004__qingjian"] = "清俭",
  [":tj004__qingjian"] = "每名角色的回合限两次，当你于摸牌阶段外不因此法获得牌后，你可以展示任意张牌并交给一名其他角色，若如此做，你摸一张牌。你给出的牌每有一种类别，当前回合角色本回合手牌上限+1。",

  ["#tj004__qingjian-invoke"] = "清俭：你可以展示任意张牌并交给一名其他角色，然后摸一张牌，当前回合角色本回合手牌上限增加给出牌的类别数",
}

qingjian:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(qingjian.name) and player:usedSkillTimes(qingjian.name, Player.HistoryTurn) < 2 and
      not player:isNude() and player.phase ~= Player.Draw then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName ~= qingjian.name then
          return #player.room:getOtherPlayers(player, false) > 0
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = #player:getCardIds("he"),
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj004__qingjian-invoke",
      skill_name = qingjian.name,
      cancelable = true,
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    local to = event:getCostData(self).tos[1]
    local types = {}
    for _, id in ipairs(cards) do
      table.insertIfNeed(types, Fk:getCardById(id).type)
    end
    player:showCards(cards)
    cards = table.filter(cards, function(id)
      return table.contains(player:getCardIds("he"), id)
    end)
    if #cards > 0 and not to.dead then
      room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, qingjian.name, nil, true, player)
    end
    if not player.dead then
      player:drawCards(1, qingjian.name)
    end
    if room.current and not room.current.dead then
      room:addPlayerMark(room.current, MarkEnum.AddMaxCardsInTurn, #types)
    end
  end,
})

-- AI: hand the cheapest card to the friend with the fewest hand cards (we draw one back, so it costs nothing);
-- no friend -> cancel
local function qingjianPlan(ai)
  if ai.mem.tj004__qingjian ~= nil then return ai.mem.tj004__qingjian end
  local plan, to = false, nil
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
  end
  local cards = table.filter(ai:getEnabledCards(), function(id)
    return not table.contains(ai.player:getCardIds("e"), id)
  end)
  if to and #cards > 0 then
    ai:sortCards(cards, "keep_value")
    plan = { to, { cards[1] } }
  end
  ai.mem.tj004__qingjian = plan
  return plan
end
qingjian:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = qingjianPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = qingjianPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return qingjian
