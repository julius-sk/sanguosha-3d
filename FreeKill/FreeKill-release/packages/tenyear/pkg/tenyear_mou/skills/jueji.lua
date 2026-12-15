
local jueji = fk.CreateSkill{
  name = "jueji",
}

Fk:loadTranslationTable{
  ["jueji"] = "谲计",
  [":jueji"] = "你使用伤害牌指定目标后，可以选择一项：1.弃置其一张牌，若此牌未对其造成伤害，其摸两张牌；"..
  "2.令其摸一张牌，若此牌对其造成伤害，你获得其两张牌。",

  ["#jueji-choice"] = "谲计：你可以对 %dest 发动“谲计”，执行一项",
  ["jueji_discard"] = "弃置其一张牌，若未对其造成伤害，其摸两张牌",
  ["jueji_draw"] = "其摸一张牌，若对其造成伤害，获得其两张牌",

  ["$jueji1"] = "",
  ["$jueji2"] = "",
}

jueji:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jueji.name) and
      data.card.is_damage_card and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "jueji_draw" }
    if data.to == player then
      if not table.find(player:getCardIds("he"), function (id)
        return not player:prohibitDiscard(id)
      end) then
        table.insert(choices, 1, "jueji_discard")
      end
    elseif not data.to:isNude() then
      table.insert(choices, 1, "jueji_discard")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "jueji_discard", "jueji_draw" },
      skill_name = jueji.name,
      prompt = "#jueji-choice::"..data.to.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { data.to }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "jueji_discard" then
      if data.to == player then
        room:askToDiscard(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = jueji.name,
          cancelable = false,
        })
      else
        local id = room:askToChooseCard(player, {
          target = data.to,
          flag = "he",
          skill_name = jueji.name,
        })
        room:throwCard(id, jueji.name, data.to, player)
      end
      data.extra_data = data.extra_data or {}
      data.extra_data.jueji_discard = data.extra_data.jueji_discard or {}
      table.insert(data.extra_data.jueji_discard, { data.to, player })
    else
      data.to:drawCards(1, jueji.name)
      if not data.to.dead and not player.dead then
        data.extra_data = data.extra_data or {}
        data.extra_data.jueji_draw = data.extra_data.jueji_draw or {}
        table.insert(data.extra_data.jueji_draw, { data.to, player })
      end
    end
  end,
})

jueji:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if data.extra_data then
      for _, v in ipairs(data.extra_data.jueji_discard or {}) do
        if v[2] == player and not (data.damageDealt and data.damageDealt[v[1]]) and not v[1].dead then
          return true
        end
      end
      for _, v in ipairs(data.extra_data.jueji_draw or {}) do
        if v[2] == player and not player.dead and (data.damageDealt and data.damageDealt[v[1]]) and not v[1]:isNude() then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, v in ipairs(data.extra_data.jueji_discard or {}) do
      if v[2] == player and not (data.damageDealt and data.damageDealt[v[1]]) and not v[1].dead then
        v[1]:drawCards(2, jueji.name)
      end
    end
    for _, v in ipairs(data.extra_data.jueji_draw or {}) do
      if v[2] == player and not player.dead and (data.damageDealt and data.damageDealt[v[1]]) and not v[1]:isNude() then
        local cards = room:askToChooseCards(player, {
          min = 2,
          max = 2,
          target = v[1],
          flag = v[1] == player and "e" or "he",
          skill_name = jueji.name,
        })
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, jueji.name, nil, false, player)
      end
    end
  end,
})

return jueji
