
local keji = fk.CreateSkill({
  name = "mini_mou__keji",
  max_branches_use_time = {
    ["mini_mou__keji_choice1"] = {
      [Player.HistoryPhase] = 1
    },
    ["mini_mou__keji_choice2"] = {
      [Player.HistoryPhase] = 1
    },
  }
})

Fk:loadTranslationTable{
  ["mini_mou__keji"] = "克己",
  [":mini_mou__keji"] = "出牌阶段各限一次，你可以选择一项：1.弃置一张手牌，获得1点护甲；2.失去1点体力，获得2点护甲。<br>" ..
  "你的手牌上限+X（X为你的护甲值）。若你不处于濒死状态，你不能使用【桃】。",

  ["#mini_mou__keji"] = "克己：你可以弃一张手牌加1护甲，或失去1点体力加2护甲",
  ["mini_mou__keji_choice1"] = "弃牌加1甲",
  ["mini_mou__keji_choice2"] = "掉血加2甲",

  ["$mini_mou__keji1"] = "事事克己，步步虚心！",
  ["$mini_mou__keji2"] = "勤学潜习，始觉自新！",
}

keji:addEffect("active", {
  anim_type = "defensive",
  prompt = "#mini_mou__keji",
  interaction = function(self, player)
    local all_choices = { "mini_mou__keji_choice1", "mini_mou__keji_choice2" }
    local choices = table.filter(all_choices, function (choice)
      return keji:withinBranchTimesLimit(player, choice, Player.HistoryPhase)
    end)
    return UI.OptionBox { options = choices, all_options = all_choices, direct_send = true }
  end,
  min_card_num = 0,
  max_card_num = 1,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select) and
      keji:withinBranchTimesLimit(player, "mini_mou__keji_choice1", Player.HistoryPhase)
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_cards == 1 then
      return { "mini_mou__keji_choice1" }
    end
    return { "mini_mou__keji_choice2" }
  end,
  history_branch = function(self, player, data)
    return data.interaction_data
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    if #effect.cards > 0 then
      room:throwCard(effect.cards, keji.name, player, player)
      if player.dead then return end
      room:changeShield(player, 1)
    else
      room:loseHp(player, 1, keji.name)
      if player.dead then return end
      room:changeShield(player, 2)
    end
  end,
}, { check_skill_limit = true })

keji:addEffect("maxcards", {
  correct_func = function(self, player)
    return player:hasSkill(keji.name) and player.shield or 0
  end,
})

keji:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return player:hasSkill(keji.name) and card and card.name == "peach" and not player.dying
  end,
})

return keji
