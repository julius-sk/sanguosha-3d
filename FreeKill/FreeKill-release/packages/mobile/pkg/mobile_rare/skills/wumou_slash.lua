
local skill = fk.CreateSkill {
  name = "#mobile__wumou__slash_skill",
}

local slash_skill = Fk.skills["slash_skill"] --[[ @as CardSkill ]]

local function withinSlashUseLimit(player, card, extra_data, to)
  return player.phase ~= Player.Play or (extra_data and extra_data.bypass_times) or
    slash_skill:withinTimesLimit(player, Player.HistoryPhase, card, "slash", to)
end

skill:addEffect("cardskill", {
  prompt = "#mobile__wumou__slash_skill",
  max_phase_use_time = 1,
  can_use = function(self, player, card, extra_data)
    if player:prohibitUse(card) then return end
    local c = Fk:getCardById(card.id, true)
    local original_skill = c:getSkill(player)
    local candidates = c.multiple_targets and original_skill.min_target_num == 0 and
      c:getDefaultTarget(player, extra_data) or Fk:currentRoom().alive_players
    if not table.find(candidates, function(p)
        return (c.multiple_targets and original_skill.min_target_num == 0 or
          (Util.CardTargetFilter(original_skill, player, p, {}, {}, c, extra_data) and
            original_skill:targetFilter(player, p, {}, {}, c, extra_data))) and
          withinSlashUseLimit(player, card, extra_data, p)
      end) then
      return false
    end
    return true
  end,
  mod_target_filter = function(self, player, to_select, selected, card, extra_data)
    return to_select ~= player
  end,
  target_filter = function(self, player, to_select, selected, _, card, extra_data)
    local c = Fk:getCardById(card.id, true)
    local original_skill = c:getSkill(player)
    if c.multiple_targets and original_skill.min_target_num == 0 then return end
    if not Util.CardTargetFilter(original_skill, player, to_select, selected, {}, c, extra_data) or
      not original_skill:targetFilter(player, to_select, selected, {}, c, extra_data) then return end
    if c.multiple_targets then
      return #selected < original_skill.max_target_num and
        withinSlashUseLimit(player, card, extra_data, to_select)
    else
      return withinSlashUseLimit(player, card, extra_data, to_select)
    end
  end,
  fix_targets = function (self, player, selected_cards, card, extra_data)
    local c = Fk:getCardById(card.id, true)
    if c.multiple_targets and c:getSkill(player).min_target_num == 0 then
      return c:getDefaultTarget(player, extra_data)
    else
      return
    end
  end,
  feasible = function (self, player, selected, selected_cards)
    if #selected_cards == 1 then
      local c = Fk:getCardById(selected_cards[1], true)
      if c.multiple_targets and c:getSkill(player).min_target_num == 0 then
        return true
      else
        return #selected > 0
      end
    end
  end,
  on_effect = slash_skill.onEffect,
})

return skill
