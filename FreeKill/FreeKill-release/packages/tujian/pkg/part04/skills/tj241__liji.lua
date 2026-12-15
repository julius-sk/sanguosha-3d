-- General: 谋留赞 (tj241__mouliuzan)
-- Skill: 力激 (tj241__liji)
-- adapted from tenyear/pkg/tenyear_huicui/skills/liji.lua

local liji = fk.CreateSkill{
  name = "tj241__liji",
  max_phase_use_time = function(self, player)
    return player:getMark("tj241__liji_times-turn")
  end,
}

Fk:loadTranslationTable{
  ["tj241__liji"] = "力激",
  [":tj241__liji"] = "出牌阶段限零次，你可以弃置一张牌，然后对一名其他角色造成1点伤害。你的回合内，本回合进入弃牌堆的牌每次达到“八”的倍数张时（全场角色小于5时改为“四”的倍数），此技能使用次数+1。",

  ["#tj241__liji"] = "力激：弃置一张牌，对一名其他角色造成1点伤害",
  ["@tj241__liji-turn"] = "力激",
}

liji:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj241__liji",
  card_num = 1,
  target_num = 1,
  times = function(self, player)
    if player.phase == Player.Play then
      return liji:getRemainUseTime(player, Player.HistoryPhase)
    end
    return -1
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:throwCard(effect.cards, liji.name, player, player)
    if not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = liji.name,
      }
    end
  end,
}, { check_skill_limit = true })

liji:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player.room.current == player and player:hasSkill(liji.name, true) then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          return true
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        n = n + #move.moveInfo
      end
    end
    local factor = #room.alive_players < 5 and 4 or 8
    local old = player:getMark("@tj241__liji-turn")
    local x = ((old + n) // factor) - (old // factor)
    if x > 0 then
      room:addPlayerMark(player, "tj241__liji_times-turn", x)
    end
    room:addPlayerMark(player, "@tj241__liji-turn", n)
  end,
})

-- AI：弃最不值钱的一张牌（不弃【桃】），对收益最大的敌人造成 1 点伤害
liji:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    local cost = ai:getBenefitOfEvents(function(logic)
      logic:throwCard({ cards[1] }, self.skill_name, player, player)
    end)
    local best, best_val = nil, 0
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if ai:isEnemy(p) then
        local v = cost + ai:getBenefitOfEvents(function(logic)
          logic:damage { from = player, to = p, damage = 1, skillName = self.skill_name }
        end)
        if v > best_val then best, best_val = { { cards[1] }, { p } }, v end
      end
    end
    return best, best_val
  end,
})

return liji
