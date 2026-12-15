
local skill = fk.CreateSkill {
  name = "chouli__analeptic_skill",
}

local analeptic_skill = Fk.skills["analeptic_skill"] ---@cast analeptic_skill CardSkill

skill:addEffect("cardskill", {
  prompt = function(self, _, _, _, extra_data)
    return extra_data.analepticRecover and "#peach_skill" or "#analeptic_skill"
  end,
  max_turn_use_time = 1,
  mod_target_filter = Util.TrueFunc,
  can_use = function(self, player, card, extra_data)
    return card:getMark("chouli-inhand") == 0 and
      Util.CanUseToSelf(self, player, card, extra_data) and
      ((extra_data and (extra_data.bypass_times or extra_data.analepticRecover)) or
      self:withinTimesLimit(player, Player.HistoryPhase, card, "analeptic", player))
  end,
  on_action = function(self, room, use, finished)
    if finished and room:getCardArea(use.card) == Card.Processing and
      use.from and not use.from.dead then
      room:delay(800)
      room:moveCardTo(use.card, Card.PlayerHand, use.from, fk.ReasonJustMove, skill.name, nil, true, use.from, "chouli-inhand")
    end
  end,
  on_use = analeptic_skill.onUse,
  on_effect = analeptic_skill.onEffect,
})

skill:addEffect(fk.CardUsing, {
  global = true,
  mute = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.type == Card.TypeTrick
  end,
  on_refresh = function (self, event, target, player, data)
    for _, id in ipairs(player:getCardIds("h")) do
      local card = Fk:getCardById(id)
      if card.name == "chouli__analeptic" and card.suit == data.card.suit then
        player.room:setCardMark(card, "chouli-inhand", 0)
      end
    end
  end,
})

skill:addEffect("maxcards", {
  global = true,
  exclude_from = function (self, player, card)
    return card.name == "chouli__analeptic"
  end,
})

skill:addAI(Fk.Ltk.AI.newCardSkillStrategy {
  keep_value = 4.1,
  use_value = 5.98,
  use_priority = 3.0,

  on_effect = function (self, logic, effect)
    if effect.extra_data and effect.extra_data.analepticRecover then
      logic:recover({
        who = effect.to,
        num = 1,
        recoverBy = effect.from,
        card = effect.card,
      })
    end
  end
})

return skill
