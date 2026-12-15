-- General: 界黄盖 (tj189__jiehuanggai)
-- Skill: 苦肉 (tj189__kurou)
-- adapted from standard_ex/pkg/general/skills/kurou.lua

local kurou = fk.CreateSkill{
  name = "tj189__kurou",
}

Fk:loadTranslationTable{
  ["tj189__kurou"] = "苦肉",
  [":tj189__kurou"] = "出牌阶段限一次，你可以失去1点体力并令你的手牌上限和体力值上限+1，直到下回合开始；当你使用了【桃】后，苦肉视为未发动过。",

  ["#tj189__kurou"] = "苦肉：你可以失去1点体力，令手牌上限和体力上限+1直到你的下回合开始",
  ["@tj189__kurou"] = "苦肉",
}

kurou:addEffect("active", {
  anim_type = "negative",
  prompt = "#tj189__kurou",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(kurou.name, Player.HistoryPhase) == 0 and player.hp > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:loseHp(player, 1, kurou.name)
    if player.dead then return end
    room:addPlayerMark(player, "@tj189__kurou", 1)
    room:changeMaxHp(player, 1)
  end,
})

kurou:addEffect("maxcards", {
  correct_func = function(self, player)
    return player:getMark("@tj189__kurou")
  end,
})

-- the bonus ends at the start of the player's next turn
kurou:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@tj189__kurou") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@tj189__kurou")
    room:setPlayerMark(player, "@tj189__kurou", 0)
    room:changeMaxHp(player, -n)
  end,
})

kurou:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(kurou.name, true) and data.card.trueName == "peach" and
      player:usedSkillTimes(kurou.name, Player.HistoryPhase) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player:setSkillUseHistory(kurou.name, 0, Player.HistoryPhase)
  end,
})

-- AI：配合“诈降”（失去体力摸三张）；体力只剩 1 时，手里有【桃】/【酒】自救才用
kurou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    if player.hp <= 1 and not table.find(player:getCardIds("h"), function(id)
      local name = Fk:getCardById(id).trueName
      return name == "peach" or name == "analeptic"
    end) then
      return nil
    end
    local n = player:hasSkill("tj189__zhaxiang") and 3 or 0
    return {}, ai:getBenefitOfEvents(function(logic)
      logic:loseHp(player, 1, self.skill_name)
      if n > 0 then logic:drawCards(player, n, "tj189__zhaxiang") end
    end)
  end,
})

return kurou
