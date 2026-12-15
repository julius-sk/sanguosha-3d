-- General: 谋刘备 (tj094__mouliubei) / Skill: 仁德
-- adapted from mobile/pkg/mobile_mougong/skills/rende.lua (GPL-3.0)：蓄力点改为“仁望”标记，回合开始时获得。
local rende = fk.CreateSkill({
  name = "tj094__rende",
  max_branches_use_time = function(self, player)
    local ret = {
      use = {
        [Player.HistoryTurn] = 1,
      }
    }
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryPhase] = 1,
      }
    end
    return ret
  end,
})

Fk:loadTranslationTable{
  ["tj094__rende"] = "仁德",
  [":tj094__rende"] = "你的回合开始时，你获得2枚“仁望”（至多8枚）；出牌阶段每名角色限一次，你可以将任意张牌交给一名其他角色，然后你获得等量的“仁望”标记。每回合限一次，你可以弃2枚“仁望”并视为使用或打出一张基本牌。",

  ["#tj094__rende"] = "仁德：将任意张牌交给其他角色获得“仁望”，或弃2枚“仁望”视为使用基本牌",
  ["tj094__rende_give"] = "给牌并获得等量“仁望”",
  ["tj094__rende_use"] = "弃2枚“仁望”视为使用或打出基本牌",
  ["#tj094__rende-give"] = "仁德：将任意张牌交给其他角色，获得等量“仁望”",
  ["@tj094__renwang"] = "仁望",
  ["#tj094__rende-use"] = "仁德：弃2枚“仁望”，视为使用或打出基本牌",
}

local MARK = "@tj094__renwang"
local function addRenwang(player, n)
  local room = player.room
  local v = math.max(0, math.min(8, player:getMark(MARK) + n))
  room:setPlayerMark(player, MARK, v)
end

rende:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = function(self, player, selected_cards)
    if self.interaction.data == "tj094__rende_give" then
      return "#tj094__rende-give"
    elseif self.interaction.data == nil and player.phase == Player.Play and Fk.currentResponsePattern == nil then
      return "#tj094__rende"
    else
      return "#tj094__rende-use"
    end
  end,
  fix_targets = function(self, player, selected_cards, _, extra_data)
    if self.interaction.data == nil or self.interaction.data == "tj094__rende_use" then return {} end
    local card = self:viewAs(player, selected_cards)
    if card and (card:getFixedTargets(player, extra_data) or card.is_passive) then
      return {}
    end
    return nil
  end,
  interaction_helper = function(self, player)
    if player.phase == Player.Play and Fk.currentResponsePattern == nil then
      if self.interaction.data == nil then
        local choices = { "tj094__rende_give" }
        if player:getMark(MARK) > 1 and
          rende:withinBranchTimesLimit(player, "use", Player.HistoryTurn) then
          choices = { "tj094__rende_give", "tj094__rende_use" }
        end
        local op_spec = {   ---@class OptionBoxParams
          options = choices,
          all_options = { "tj094__rende_give", "tj094__rende_use" }
        }
        return UI.OptionBox(op_spec)
      elseif self.interaction.data == "tj094__rende_give" then
        return {}
      end
    end
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(rende.name, all_names, {})
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = ".",
  },
  card_filter = function(self, player, to_select, selected)
    return self.interaction.data == "tj094__rende_give"
  end,
  target_filter = function(self, player, to_select, selected, selected_cards, card, extra_data)
    if self.interaction.data == "tj094__rende_give" then
      return #selected == 0 and to_select ~= player and
        rende:withinBranchTimesLimit(player, tostring(to_select.id), Player.HistoryPhase)
    else
      return false
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    if self.interaction.data == "tj094__rende_give" then
      return #selected == 1 and #selected_cards > 0
    end
    --这里必须要写return false，否则会因为req不识别nil而不更新button
    return false
  end,
  on_use = function(self, room, effect, card, params)
    local player = effect.from
    if card then
      player:addSkillBranchUseHistory(rende.name, "use", 1)
      addRenwang(player, -2)
      return ViewAsSkill:onUse(room, effect, card, params)
    else
      local target = effect.tos[1]
      player:addSkillBranchUseHistory(rende.name, tostring(target.id), 1)
      room:addTableMarkIfNeed(player, rende.name, target)
      room:moveCardTo(effect.cards, Card.PlayerHand, target, fk.ReasonGive, rende.name, nil, false, player)
      if player.dead then return end
      addRenwang(player, #effect.cards)
    end
  end,
  view_as = function(self, player, cards)
    if Fk.all_card_types[self.interaction.data] then
      return Fk:cloneCard(self.interaction.data, nil, nil, rende.name)
    end
  end,
  enabled_at_response = function(self, player, response)
    return player:getMark(MARK) > 1 and
      rende:withinBranchTimesLimit(player, "use", Player.HistoryTurn)
  end,
})

rende:addEffect(fk.TurnStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(rende.name) and player:getMark(MARK) < 8
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    addRenwang(player, 2)
  end,
})



-- AI（出牌阶段给牌）：给手牌最少的队友，交出超过体力值的那部分最不值钱的手牌（至少 1 张、自己要留够体力值张）。
-- 弃“仁望”视为基本牌（出闪/桃/杀响应）交给引擎默认
rende:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local to
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if ai:isFriend(p) and rende:withinBranchTimesLimit(player, tostring(p.id), Player.HistoryPhase) and
        (not to or p:getHandcardNum() < to:getHandcardNum()) then
        to = p
      end
    end
    if not to then return nil end
    local cards = player:getCardIds("h")
    local n = #cards - player.hp
    if n < 1 then return nil end
    ai:sortCards(cards, "keep_value")
    return { table.slice(cards, 1, n + 1), { to }, "tj094__rende_give" }, 20 * n
  end,
})

return rende
