
local xiechen = fk.CreateSkill{
  name = "ofl_evil__xiechen",
}

Fk:loadTranslationTable{
  ["ofl_evil__xiechen"] = "邪谶",
  [":ofl_evil__xiechen"] = "出牌阶段限两次，你可以弃置一张牌，对一名角色造成1点伤害。",

  ["#ofl_evil__xiechen"] = "邪谶：弃一张牌，对一名角色造成1点伤害",
}

xiechen:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl_evil__xiechen",
  card_num = 1,
  target_num = 1,
  can_use = function (self, player)
    return player:usedSkillTimes(xiechen.name, Player.HistoryPhase) < 2
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:throwCard(effect.cards, xiechen.name, player, player)
    if not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = xiechen.name,
      }
    end
  end,
})

xiechen:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local cards = ai:getEnabledCards()
    local targets = ai:getEnabledTargets()
    if #cards < 1 or #targets == 0 then return {}, -1000 end

    cards = table.filter(cards, function(id)
      return ai:getCardValue(id) <= 100
    end)
    ai:sortCards(cards, "use_value")
    local throw_cards = { cards[1] }

    local benefits = {}
    for _, p in ipairs(targets) do
      local cost_benefit, effect_benefit = 0, 0
      cost_benefit = ai:getBenefitOfEvents(function(logic)
        logic:throwCard(throw_cards, self.skill_name, player, player)
      end)
      effect_benefit = ai:getBenefitOfEvents(function(logic)
        logic:damage({
          from = player,
          to = p,
          damage = 1,
        })
      end)
      benefits[#benefits + 1] = { p, cost_benefit + effect_benefit }
    end

    table.sort(benefits, function(a, b) return a[2] > b[2] end)
    if #benefits == 0 then return {}, -1000 end

    return { throw_cards, { benefits[1][1] } }, benefits[1][2]
  end,
})

return xiechen
