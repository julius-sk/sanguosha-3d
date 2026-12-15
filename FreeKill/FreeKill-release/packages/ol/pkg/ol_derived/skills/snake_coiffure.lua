
local skill = fk.CreateSkill {
  name = "#snake_coiffure_skill",
  attached_equip = "snake_coiffure",
}

skill:addAuxActiveSkill("#snake_coiffure_active", {
  min_card_num = 0,
  max_card_num = 1,
  target_num = 0,
  interaction = UI.OptionBox { options = { "draw1", "snake_coiffure_put" }, direct_send = true },
  card_filter = function (self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select)
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_cards == 0 then
      return { "draw1" }
    else
      return { "snake_coiffure_put" }
    end
  end,
})

skill:addEffect(fk.EventPhaseEnd, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and player.phase == Player.Play
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#snake_coiffure_active",
      prompt = "#snake_coiffure-invoke",
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = event:getCostData(self).cards or {}
    if #card > 0 then
      player:addToPile("$snake_coiffure", card, false, skill.name, player)
    else
      player:drawCards(1, skill.name)
    end
  end,
})

skill:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and #player:getPile("$snake_coiffure") > 0
  end,
  on_use = function (self, event, target, player, data)
    player.room:moveCardTo(player:getPile("$snake_coiffure"), Card.PlayerHand, player, fk.ReasonJustMove, skill.name, nil, false, player)
  end,
})

return skill
