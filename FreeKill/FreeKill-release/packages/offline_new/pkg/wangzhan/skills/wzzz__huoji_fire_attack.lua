
local skill = fk.CreateSkill {
  name = "wzzz__huoji_skill",
}

skill:addEffect("cardskill", {
  prompt = "#fire_attack_skill",
  target_num = 1,
  mod_target_filter = function(self, _, to_select, _, _, _)
    return not to_select:isKongcheng()
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local from = effect.from
    local to = effect.to
    if to:isKongcheng() then return end

    effect.extra_data = effect.extra_data or {}

    local showCard
    if (from:hasSkill("wzzz__huoji") and
      (room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode") or room:isGameMode("3v3_mode"))) or
      from:hasSkill("wzzz2__huoji") then
        showCard = room:askToChooseCard(from, {
          target = to,
          flag = "h",
          skill_name = "fire_attack_skill",
          prompt = "#wzzz__huoji-show::" .. to.id,
        })
    else
      showCard = room:askToCards(to, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = "fire_attack_skill",
        cancelable = false,
        pattern = ".|.|.|hand",
        prompt = "#fire_attack-show:" .. from.id,
      })[1]
    end

    to:showCards(showCard)
    effect.extra_data.fire_attack_show = { showCard }

    showCard = Fk:getCardById(showCard)

    local cards = {}
    if (from:hasSkill("wzzz__huoji") and
      (room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode") or room:isGameMode("3v3_mode"))) or
      from:hasSkill("wzzz2__huoji") then
      cards = room:askToDiscard(from, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = "fire_attack_skill",
        cancelable = true,
        pattern = ".|.|" .. showCard:getColorString(),
        prompt = "#fire_attack-discard:" .. to.id .. "::" .. showCard:getColorString(),
      })
    else
      local extra, n = {}, 0
      if from:hasSkill("wzzz__huoji") then
        n = 4
        room.logic:getActualDamageEvents(1, function (e)
          local damage = e.data
          if damage.from == from and damage.card and damage.card.trueName == "fire_attack" and not damage.chain then
            n = n - 1
          end
        end, Player.HistoryTurn)
        extra = table.filter(room:getNCards(n), function (id)
          return Fk:getCardById(id):compareSuitWith(showCard)
        end)
      end
      local ids = table.filter(from:getCardIds("h"), function (id)
        return not from:prohibitDiscard(id) and Fk:getCardById(id):compareSuitWith(showCard)
      end)
      cards = room:askToCards(from, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = skill.name,
        cancelable = true,
        pattern = tostring(Exppattern{ id = table.connect(ids, extra) }),
        prompt = "#fire_attack-discard:" .. to.id .. "::" .. showCard:getSuitString(),
        expand_pile = room:getNCards(n),
      })
      if #cards > 0 then
        room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonDiscard, "fire_attack_skill", nil, true, from)
      end
    end

    if #cards > 0 and not to.dead then
      effect.extra_data.fire_attack_discard = cards
      room:damage({
        from = from,
        to = to,
        card = effect.card,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = skill.name,
      })
    end
  end,
})

return skill
