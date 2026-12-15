-- General: 费祎 (tj116__feiyi) / Skill: 晏如 (tj116__yanru)
-- adapted from ol/pkg/qifu/skills/yanru.lua (FreeKill community package, GPL-3.0)
local tj116__yanru = fk.CreateSkill{
  name = "tj116__yanru",
  max_branches_use_time = {
    ["odd"] = {
      [Player.HistoryPhase] = 1
    },
    ["even"] = {
      [Player.HistoryPhase] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["tj116__yanru"] = "晏如",
  [":tj116__yanru"] = "出牌阶段各限一次，若你的手牌数为：奇数，你可以摸三张牌并弃置至少半数手牌；偶数，你可以弃置至少半数手牌并摸三张牌。",

  ["#yanru1"] = "晏如：你可以摸三张牌，然后弃置至少半数手牌",
  ["#yanru2"] = "晏如：你可以弃置至少%arg张手牌，然后摸三张牌",
  ["#tj116__yanru-discard"] = "晏如：请弃置至少%arg张手牌",

}

tj116__yanru:addEffect("active", {
  anim_type = "drawcard",
  min_card_num = 0,
  target_num = 0,
  prompt = function (self, player)
    if player:getHandcardNum() % 2 == 0 then
      return "#yanru2:::"..(player:getHandcardNum() // 2)
    else
      return "#yanru1"
    end
  end,
  can_use = function(self, player)
    if player:getHandcardNum() % 2 == 0 then
      return not player:isKongcheng() and tj116__yanru:withinBranchTimesLimit(player, "even", Player.HistoryPhase)
    else
      return tj116__yanru:withinBranchTimesLimit(player, "odd", Player.HistoryPhase)
    end
  end,
  card_filter = function (self, player, to_select, selected)
    if player:getHandcardNum() % 2 == 0 then
      return table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
    else
      return false
    end
  end,
  target_filter = Util.FalseFunc,
  feasible = function (self, player, selected, selected_cards)
    if player:getHandcardNum() % 2 == 0 then
      return #selected_cards >= (player:getHandcardNum() // 2)
    else
      return true
    end
  end,
  history_branch = function(self, player, data)
    if player:getHandcardNum() % 2 == 0 then
      return "even"
    else
      return "odd"
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local data = effect.cost_data or {}
    if data.history_branch == "even" then
      room:setPlayerMark(player, "yanru2-phase", 1)
      room:throwCard(effect.cards, tj116__yanru.name, player, player)
      if not player.dead then
        player:drawCards(3, tj116__yanru.name)
      end
    else
      room:setPlayerMark(player, "yanru1-phase", 1)
      player:drawCards(3, tj116__yanru.name)
      if not player.dead and not player:isKongcheng() then
        local handcard_num = player:getHandcardNum()
        room:askToDiscard(player, {
          min_num = handcard_num // 2,
          max_num = handcard_num,
          include_equip = false,
          skill_name = tj116__yanru.name,
          prompt = "#tj116__yanru-discard:::"..(handcard_num // 2),
          cancelable = false,
        })
      end
    end
  end,
}, { check_skill_limit = true })

-- AI: use a branch when it does not shrink the hand.
--   odd n: draw 3, discard (n+3)//2  -> net ceil((n+3)/2)-n  (>= 0 for n <= 3)
--   even n: discard n/2, draw 3      -> net 3-n/2             (>= 0 for n <= 6), discarding the least valuable
tj116__yanru:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      -- the odd branch's askToDiscard lands here first: hand it to discard_skill's own AI
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local n = ai.player:getHandcardNum()
    if n % 2 == 1 then
      local net = (n + 4) // 2 - n
      if net < 0 then return nil end
      return { {}, {} }, 10 + 40 * net
    end
    local k = n // 2
    if 3 - k < 0 then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return table.contains(ai.player:getCardIds("h"), id)
    end)
    if #cards < k then return nil end
    ai:sortCards(cards, "keep_value")
    return { table.slice(cards, 1, k + 1), {} }, 10 + 40 * (3 - k)
  end,
})

return tj116__yanru
