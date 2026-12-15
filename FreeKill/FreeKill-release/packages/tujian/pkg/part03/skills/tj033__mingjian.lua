-- General: tj033__jiecaorui (界曹叡)  Skill: 明鉴
-- adapted from tenyear/pkg/tenyear_ex/skills/mingjian.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：交任意张手牌；「每轮限一次，你或该角色造成伤害后，你可以发动一次恢拓」。
-- 用户裁定（2026-12-11）：「该角色」的身份持续到该角色的（下个）回合结束。同时只记最近一次选择的角色。

local mingjian = fk.CreateSkill {
  name = "tj033__mingjian",
}

Fk:loadTranslationTable{
  ["tj033__mingjian"] = "明鉴",
  [":tj033__mingjian"] = "出牌阶段限一次，你可以将任意张手牌交给一名其他角色，然后该角色下回合的手牌上限+1，且出牌阶段内可以多使用一张【杀】。每轮限一次，你或该角色造成伤害后，你可以发动一次”恢拓“。",

  ["#tj033__mingjian"] = "明鉴：将任意张手牌交给一名其他角色，其下回合手牌上限和【杀】次数+1",
  ["@@tj033__mingjian"] = "明鉴",
  ["@@tj033__mingjian-turn"] = "明鉴",
  ["@@tj033__mingjian_to"] = "明鉴",
}

mingjian:addEffect("active", {
  anim_type = "support",
  prompt = "#tj033__mingjian",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return not player:isKongcheng() and player:usedSkillTimes(mingjian.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMarkIfNeed(target, "@@tj033__mingjian", player.id)
    -- 「该角色」：只记最近一次选择的角色
    for _, p in ipairs(room.players) do
      if p ~= target and table.contains(p:getTableMark("@@tj033__mingjian_to"), player.id) then
        room:removeTableMark(p, "@@tj033__mingjian_to", player.id)
      end
    end
    room:addTableMarkIfNeed(target, "@@tj033__mingjian_to", player.id)
    room:moveCardTo(effect.cards, Player.Hand, target, fk.ReasonGive, mingjian.name, nil, false, player)
  end,
})

mingjian:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj033__mingjian") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj033__mingjian-turn", player:getMark("@@tj033__mingjian"))
    room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, #player:getTableMark("@@tj033__mingjian"))
    room:setPlayerMark(player, "@@tj033__mingjian", 0)
  end,
})

-- 明鉴角色的回合结束后，不再是「该角色」
mingjian:addEffect(fk.TurnEnd, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj033__mingjian_to") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj033__mingjian_to", 0)
  end,
})

mingjian:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if player:getMark("@@tj033__mingjian-turn") ~= 0 and skill.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return #player:getTableMark("@@tj033__mingjian-turn")
    end
  end,
})

-- 每轮限一次，你或该角色造成伤害后，你可以发动一次“恢拓”
mingjian:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target and player:hasSkill(mingjian.name) and player:hasSkill("tj033__huituo") and
      (target == player or table.contains(target:getTableMark("@@tj033__mingjian_to"), player.id)) and
      player:usedEffectTimes(self.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    -- 询问交给恢拓自己做；没有选人就不算发动
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = "tj033__huituo",
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      prompt = "#tj033__huituo-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local huituo = Fk.skills["tj033__huituo"]
    event:setCostData(huituo, { tos = event:getCostData(self).tos })
    huituo:use(event, target, player, data)
  end,
})

mingjian:addLoseEffect(function(self, player)
  local room = player.room
  for _, p in ipairs(room.players) do
    if table.contains(p:getTableMark("@@tj033__mingjian_to"), player.id) then
      room:removeTableMark(p, "@@tj033__mingjian_to", player.id)
    end
  end
end)

-- AI：出完其他牌后，把多出手牌上限的牌（至少一张，最不值钱的）交给手牌最少的队友。
mingjian:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    -- 明鉴的伤害效果里会借用恢拓的选人询问，转交给那一层（见 ai-guide 坑 7）
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local to
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
    end
    if not to then return end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    local n = math.max(1, #cards - player:getMaxCards())
    return { table.slice(cards, 1, n + 1), { to } }, 20
  end,
})

return mingjian
