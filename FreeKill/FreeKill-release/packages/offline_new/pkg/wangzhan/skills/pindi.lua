
local pindi = fk.CreateSkill {
  name = "wzzz__pindi",
  max_branches_use_time = function(self, player)
    local ret = {
      ["basic"] = {
        [Player.HistoryPhase] = 1
      },
      ["trick"] = {
        [Player.HistoryPhase] = 1
      },
      ["equip"] = {
        [Player.HistoryPhase] = 1
      },
    }
    for _, to in ipairs(Fk:currentRoom().players) do
      ret[tostring(to.id)] = {
        [Player.HistoryPhase] = 1,
      }
    end
    return ret
  end,
}

Fk:loadTranslationTable{
  ["wzzz__pindi"] = "品第",
  [":wzzz__pindi"] = "出牌阶段每名角色限一次，你可以弃置一张牌并选择一名角色（不能弃置相同类型的牌），令其摸X张牌或令其弃置X张牌"..
  "（X为本回合此技能发动次数）。若其已受伤，你横置。",

  ["#wzzz__pindi"] = "品第：弃置一张未弃置过类别的牌，令一名角色摸牌或弃牌（%arg张）",

  ["$wzzz__pindi1"] = "依才封级，以能定品。",
  ["$wzzz__pindi2"] = "德以定阶，才乃论品。",
}

pindi:addEffect("active", {
  anim_type = "control",
  prompt = function(self, player)
    return "#wzzz__pindi:::"..(player:usedSkillTimes(pindi.name, Player.HistoryTurn) + 1)
  end,
  card_num = 1,
  target_num = 1,
  interaction = UI.OptionBox { options = { "draw_card", "discard_card" }, direct_send = true },
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_cards == 1 and #selected_targets == 1 then
      if selected_targets[1]:isNude() then
        return { "draw_card" }
      end
      return { "draw_card", "discard_card" }
    end
    return {}
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select) and
      pindi:withinBranchTimesLimit(player, Fk:getCardById(to_select):getTypeString(), Player.HistoryPhase)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and pindi:withinBranchTimesLimit(player, tostring(to_select.id), Player.HistoryPhase)
  end,
  on_cost = function (self, player, data, extra_data)
    return { history_branch = tostring(data.tos[1].id) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    player:addSkillBranchUseHistory(pindi.name, Fk:getCardById(effect.cards[1]):getTypeString(), 1)
    local n = player:usedSkillTimes(pindi.name, Player.HistoryTurn)
    room:throwCard(effect.cards, pindi.name, player)
    if not target.dead then
      if effect.interaction_data == "draw_card" then
        target:drawCards(n, pindi.name)
      else
        room:askToDiscard(target, {
          skill_name = pindi.name,
          min_num = n,
          max_num = n,
          include_equip = true,
          cancelable = false,
        })
      end
    end
    if target:isWounded() and not player.dead then
      player:setChainState(true)
    end
  end,
})

return pindi
