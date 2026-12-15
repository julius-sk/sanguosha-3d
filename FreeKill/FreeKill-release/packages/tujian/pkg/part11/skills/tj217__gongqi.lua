-- General: 军韩当 (tj217__junhandang) / Skill: 弓骑 (tj217__gongqi)  -- original
local gongqi = fk.CreateSkill {
  name = "tj217__gongqi",
}

Fk:loadTranslationTable{
  ["tj217__gongqi"] = "弓骑",
  [":tj217__gongqi"] = "出牌阶段限一次，你可以弃置一张牌，直到你的下回合开始时，你和一名由你指定的另一名角色攻击范围+2，且你们使用与此牌花色相同的【杀】不计入次数限制。若此牌为装备牌，你可以弃置其他角色的一张牌且你下次使用即时牌无法被响应。",
  ["#tj217__gongqi"] = "弓骑：弃置一张牌并选择另一名角色，你们攻击范围+2、使用该花色的【杀】不计次数，直到你的下回合开始",
  ["#tj217__gongqi-discard"] = "弓骑：你可以弃置一名其他角色的一张牌",
  ["@tj217__gongqi"] = "弓骑",
  ["@@tj217__gongqi_noresp"] = "弓骑 不可响应",
}

gongqi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj217__gongqi",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(gongqi.name, Player.HistoryPhase) == 0 and not player:isNude()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player, to = effect.from, effect.tos[1]
    local card = Fk:getCardById(effect.cards[1])
    local suit, is_equip = card:getSuitString(true), card.type == Card.TypeEquip
    room:throwCard(effect.cards, gongqi.name, player, player)
    if player.dead then return end
    for _, p in ipairs{ player, to } do
      if not p.dead then
        room:addPlayerMark(p, "tj217__gongqi_range", 2)
        if suit ~= "log_nosuit" then room:addTableMarkIfNeed(p, "@tj217__gongqi", suit) end
        room:addTableMark(player, "tj217__gongqi_targets", p.id)
      end
    end
    if is_equip then
      local targets = table.filter(room:getOtherPlayers(player, false), function(p) return not p:isNude() end)
      if #targets > 0 then
        local tos = room:askToChoosePlayers(player, {
          targets = targets, min_num = 1, max_num = 1,
          prompt = "#tj217__gongqi-discard", skill_name = gongqi.name, cancelable = true,
        })
        if #tos > 0 then
          local id = room:askToChooseCard(player, { target = tos[1], flag = "he", skill_name = gongqi.name })
          room:throwCard(id, gongqi.name, tos[1], player)
        end
      end
      if not player.dead then room:setPlayerMark(player, "@@tj217__gongqi_noresp", 1) end
    end
  end,
})

gongqi:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark("tj217__gongqi_range")
  end,
})

gongqi:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card.trueName == "slash" and
      table.contains(player:getTableMark("@tj217__gongqi"), card:getSuitString(true))
  end,
})

gongqi:addEffect(fk.PreCardUse, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and
      table.contains(player:getTableMark("@tj217__gongqi"), data.card:getSuitString(true))
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

gongqi:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj217__gongqi_noresp") > 0 and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj217__gongqi_noresp", 0)
    data.disresponsiveList = table.simpleClone(player.room.players)
  end,
})

gongqi:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getTableMark("tj217__gongqi_targets") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, id in ipairs(player:getTableMark("tj217__gongqi_targets")) do
      local p = room:getPlayerById(id)
      room:setPlayerMark(p, "tj217__gongqi_range", 0)
      room:setPlayerMark(p, "@tj217__gongqi", 0)
    end
    room:setPlayerMark(player, "tj217__gongqi_targets", 0)
  end,
})

-- AI（出牌阶段）：手里有 ≥ 2 张【杀】时，弃一张非【杀】非【桃】的牌（优先与某张【杀】同花色，让【杀】不计次数；
-- 有闲置的装备牌时优先弃装备，可再弃敌人一张牌），指定手牌最多的友方共享攻击范围；没有友方就指定自己以外任意一人不划算，不发动。
gongqi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then -- 弃敌人牌时的选人
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local slash_suits = {}
    for _, id in ipairs(player:getCardIds("h")) do
      local c = Fk:getCardById(id)
      if c.trueName == "slash" then slash_suits[c.suit] = (slash_suits[c.suit] or 0) + 1 end
    end
    local nslash = 0
    for _, n in pairs(slash_suits) do nslash = nslash + n end
    if nslash < 2 then return nil end
    local friend
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not friend or p:getHandcardNum() > friend:getHandcardNum()) then friend = p end
    end
    if not friend then return nil end
    local best, best_score
    for _, id in ipairs(ai:getEnabledCards()) do
      local c = Fk:getCardById(id)
      if c.trueName ~= "slash" and c.trueName ~= "peach" then
        local score = -ai:getCardValue(id, "keep_value")
        if slash_suits[c.suit] then score = score + 100 end
        if c.type == Card.TypeEquip and table.contains(player:getCardIds("h"), id) then score = score + 60 end
        if not best_score or score > best_score then best, best_score = id, score end
      end
    end
    if not best then return nil end
    return { { best }, { friend } }, 40
  end,
})
gongqi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return gongqi
