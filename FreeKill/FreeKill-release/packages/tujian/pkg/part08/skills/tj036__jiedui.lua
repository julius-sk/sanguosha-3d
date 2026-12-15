-- General: 杨修 (tj036__yangxiu)
-- Skill: 捷对 (tj036__jiedui)
-- original

local jiedui = fk.CreateSkill {
  name = "tj036__jiedui",
}

Fk:loadTranslationTable{
  ["tj036__jiedui"] = "捷对",
  [":tj036__jiedui"] = "出牌阶段限一次，你可以观看一名角色的手牌并选择一张字数为X的基本或非延时锦囊手牌，然后你可以弃置字数和为X的牌，令其视为使用该手牌，目标数至多为X，目标由你指定且无距离限制。",

  ["#tj036__jiedui"] = "捷对：观看一名角色的手牌并选择其中一张基本牌或普通锦囊牌",
  ["#tj036__jiedui-card"] = "捷对：选择 %dest 的一张基本牌或普通锦囊牌",
  ["#tj036__jiedui-discard"] = "捷对：你可以弃置牌名字数之和为%arg的牌，令 %dest 视为使用【%arg2】",
  ["#tj036__jiedui-target"] = "捷对：为 %dest 视为使用的【%arg】指定至多%arg2个目标",
  ["tj036__jiedui_discard"] = "捷对",
}

jiedui:addEffect("active", {
  anim_type = "control",
  prompt = "#tj036__jiedui",
  card_num = 0,
  target_num = 1,
  max_phase_use_time = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(jiedui.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local hand = target:getCardIds("h")
    local available = table.filter(hand, function(id)
      local c = Fk:getCardById(id)
      return (c.type == Card.TypeBasic or c:isCommonTrick()) and not c.is_passive and
        c.trueName ~= "collateral"
    end)
    if #available == 0 then
      room:viewCards(player, { cards = hand, skill_name = jiedui.name })
      return
    end
    local chosen, choice = room:askToChooseCardsAndChoice(player, {
      cards = available,
      all_cards = hand,
      choices = { "OK" },
      cancel_choices = { "Cancel" },
      min_num = 1,
      max_num = 1,
      skill_name = jiedui.name,
      prompt = "#tj036__jiedui-card::"..target.id,
    })
    if type(chosen) ~= "table" or #chosen == 0 or choice == "Cancel" then return end
    local real = Fk:getCardById(chosen[1])
    local name = real.name
    local x = real:getNameLength()
    if player.dead or target.dead or player:isNude() then return end

    -- optional cost: discard cards whose name lengths sum to X
    room:setPlayerMark(player, "tj036__jiedui_x", x)
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj036__jiedui_discard",
      prompt = "#tj036__jiedui-discard::"..target.id..":"..x..":"..name,
      cancelable = true,
    })
    room:setPlayerMark(player, "tj036__jiedui_x", 0)
    if not (success and dat and #dat.cards > 0) then return end
    room:throwCard(dat.cards, jiedui.name, player, player)
    if player.dead or target.dead then return end

    local card = Fk:cloneCard(name)
    card.skillName = jiedui.name
    if target:prohibitUse(card) then return end
    local extra = { bypass_distances = true, bypass_times = true }
    local targets = table.filter(room.alive_players, function(p)
      return not target:isProhibited(p, card) and
        card.skill:modTargetFilter(target, p, {}, card, extra)
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = x,
      targets = targets,
      skill_name = jiedui.name,
      prompt = "#tj036__jiedui-target::"..target.id..":"..name..":"..x,
      cancelable = false,
    })
    if #tos == 0 then tos = { targets[1] } end
    room:sortByAction(tos)
    room:useCard{
      from = target,
      tos = tos,
      card = card,
      extraUse = true,
    }
  end,
})

-- choose own cards whose name lengths sum to exactly X (X is stored in a mark while asking)
jiedui:addAuxActiveSkill("tj036__jiedui_discard", {
  target_num = 0,
  min_card_num = 1,
  card_filter = function(self, player, to_select, selected)
    local card = Fk:getCardById(to_select)
    if player:prohibitDiscard(card) then return false end
    local sum = card:getNameLength()
    for _, id in ipairs(selected) do
      sum = sum + Fk:getCardById(id):getNameLength()
    end
    return sum <= player:getMark("tj036__jiedui_x")
  end,
  feasible = function(self, player, selected, selected_cards)
    local sum = 0
    for _, id in ipairs(selected_cards) do
      sum = sum + Fk:getCardById(id):getNameLength()
    end
    return #selected_cards > 0 and sum == player:getMark("tj036__jiedui_x")
  end,
})

-- AI：对手牌最多的队友发动（选哪张牌由引擎随机）；之后只在「令其视为使用这张牌」的收益大于弃牌代价时弃牌，
-- 目标挑收益为正的前 X 名角色。
local function jieduiInfo(ai, prompt)
  local parts = prompt:split(":")
  local user = ai.room:getPlayerById(tonumber(parts[3] or "") or 0)
  return user, parts
end
local function jieduiTargets(ai, user, card, x)
  local extra = { bypass_distances = true, bypass_times = true }
  local vals = {}
  for _, q in ipairs(ai.room.alive_players) do
    if not user:isProhibited(q, card) and card.skill:modTargetFilter(user, q, {}, card, extra) then
      local ok, v = pcall(ai.getBenefitOfEvents, ai, function(logic)
        logic:useCard { from = user, tos = { q }, card = card }
      end)
      table.insert(vals, { q, ok and v or 0 })
    end
  end
  table.sort(vals, function(a, b) return a[2] > b[2] end)
  local tos, sum = {}, 0
  for _, pr in ipairs(vals) do
    if pr[2] > 0 and #tos < x then table.insert(tos, pr[1]); sum = sum + pr[2] end
  end
  return tos, sum, vals
end
jiedui:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "tj036__jiedui_discard" then
      local user, parts = jieduiInfo(ai, ai.data[2] or "")
      local x, name = tonumber(parts[4] or "") or 0, parts[5]
      if not (user and name and Fk.all_card_types[name]) or x <= 0 then return nil end
      local card = Fk:cloneCard(name)
      card.skillName = self.skill_name
      local _, gain = jieduiTargets(ai, user, card, x)
      local cards = table.filter(ai.player:getCardIds("he"), function(id) return not ai.player:prohibitDiscard(id) end)
      ai:sortCards(cards, "keep_value")
      cards = table.slice(cards, 1, 11)
      local pick
      local function dfs(i, sum, chosen)
        if pick then return end
        if sum == x then pick = table.simpleClone(chosen) return end
        if i > #cards or sum > x then return end
        table.insert(chosen, cards[i])
        dfs(i + 1, sum + Fk:getCardById(cards[i]):getNameLength(), chosen)
        table.remove(chosen)
        dfs(i + 1, sum, chosen)
      end
      dfs(1, 0, {})
      if pick and gain - 50 * #pick > 0 then return { pick, {} }, 1 end
      return nil
    end
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" or #ai.player:getCardIds("he") < 2 then return nil end
    local best
    for _, t in ipairs(ai:getEnabledTargets()) do
      if t ~= ai.player and ai:isFriend(t) and (not best or t:getHandcardNum() > best:getHandcardNum()) then best = t end
    end
    if best then return { {}, { best } }, 20 end
    return nil
  end,
})
jiedui:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local user, parts = jieduiInfo(ai, ai.data[2] or "")
    local name, x = parts[4], tonumber(parts[5] or "") or 1
    if not (user and name and Fk.all_card_types[name]) then return nil end
    local card = Fk:cloneCard(name)
    card.skillName = self.skill_name
    local tos, _, vals = jieduiTargets(ai, user, card, x)
    local enabled = ai:getEnabledTargets()
    tos = table.filter(tos, function(q) return table.contains(enabled, q) end)
    if #tos == 0 and vals[1] and table.contains(enabled, vals[1][1]) then tos = { vals[1][1] } end
    return tos, 1
  end,
})

return jiedui
