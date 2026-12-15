local skill = fk.CreateSkill {
  name = "wd_poison__slash_skill",
}

Fk:loadTranslationTable{
  ["#ice_damage_skill-invoke"] = "冰杀：你可以防止对 %dest 造成的冰冻伤害，改为依次弃置其两张牌",
}

local slash_skill = Fk.skills["slash_skill"] --[[ @as ActiveSkill ]]

skill:addEffect("cardskill", {
  prompt = function(self, player, selected_cards)
    local card = Fk:cloneCard("wd_poison__slash")
    card:addSubcards(selected_cards)
    local max_num = self:getMaxTargetNum(player, card)
    if max_num > 1 then
      local num = #table.filter(Fk:currentRoom().alive_players, function (p)
        return p ~= player and not player:isProhibited(p, card)
      end)
      max_num = math.min(num, max_num)
    end
    return max_num > 1 and "#wd_poison__slash_skill_multi:::" .. max_num or "#wd_poison__slash_skill"
  end,
  max_phase_use_time = 1,
  target_num = 1,
  can_use = slash_skill.canUse,
  mod_target_filter = slash_skill.modTargetFilter,
  target_filter = slash_skill.targetFilter,
  on_effect = function(self, room, effect)
    room:damage({
      from = effect.from,
      to = effect.to,
      card = effect.card,
      damage = 1,
      damageType = fk.wdPoisonDamage,
      skillName = skill.name,
    })
  end,
})

skill:addEffect(fk.EnterDying, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and data.damage and data.damage.damageType == fk.wdPoisonDamage and not data.damage.chain
  end,
  on_refresh = function (self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.wdPoison = true
  end,
})

skill:addEffect("prohibit", {
  global = true,
  prohibit_use = function(self, player, card)
    if card and card.name == "peach" and player.dying then
      if RoomInstance and RoomInstance.logic:getCurrentEvent().event == GameEvent.Dying then
        local data = RoomInstance.logic:getCurrentEvent().data
        return data and data.extra_data and data.extra_data.wdPoison
      end
    end
  end,
})

return skill
