
local cuixian = fk.CreateSkill {
  name = "cuixian",
}

Fk:loadTranslationTable{
  ["cuixian"] = "摧先",
  [":cuixian"] = "你使用实体伤害牌指定其他角色为唯一目标后，可以将你与其各一张牌置于其武将牌上，称为“摧先”牌，"..
  "然后若此牌造成伤害，你获得其一半数量的“摧先”牌（向上取整）。"..
  "武将牌上有“摧先”牌的角色回合开始时，你选择一项：1.获得其“摧先”牌中的非伤害牌；"..
  "2.其获得“摧先”牌中的伤害牌，然后你视为对其使用【决斗】。",

  ["#cuixian-invoke"] = "摧先：你可以将你与 %dest 各一张牌置为其“摧先”",
  ["#cuixian-ask"] = "摧先：将双方各一张牌置为其“摧先”",
  ["#cuixian-prey"] = "摧先：获得 %dest %arg张“摧先”牌",
  ["#cuixian-choice"] = "摧先：%dest 的回合，请选择一项",
  ["cuixian_prey"] = "获得其非伤害“摧先”牌",
  ["cuixian_duel"] = "其获得伤害“摧先”牌，你视为对其使用【决斗】",

  ["$cuixian1"] = "",
  ["$cuixian2"] = "",
}

Fk:addPoxiMethod{
  name = cuixian.name,
  prompt = "#cuixian-ask",
  card_filter = function(to_select, selected, data)
    if #selected == 0 then
      return true
    elseif #selected == 1 then
      if table.contains(data[1][2], selected[1]) then
        return table.contains(data[2][2], to_select)
      else
        return table.contains(data[1][2], to_select)
      end
    end
  end,
  feasible = function(selected)
    return #selected == 2
  end,
  default_choice = function (data, extra_data)
    return { data[1][2][1], data[2][2][1] }
  end,
}

cuixian:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(cuixian.name) and
      data.card.is_damage_card and #Card:getIdList(data.card) > 0 and
      data:isOnlyTarget(data.to) and data.to ~= player and not data.to:isNude() and not player:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = cuixian.name,
      prompt = "#cuixian-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    data.extra_data.cuixian = { player, data.to }
    local card_data, extra_data, visible_data = {}, {}, {}
    table.insert(card_data, { data.to:toLogString(), data.to:getCardIds("he") })
    for _, id in ipairs(data.to:getCardIds("he")) do
      if not player:cardVisible(id) then
        visible_data[tostring(id)] = false
      end
    end
    if next(visible_data) == nil then visible_data = nil end
    extra_data.visible_data = visible_data
    table.insert(card_data, { player:toLogString(), player:getCardIds("he") })
    local result = room:askToPoxi(player, {
      poxi_type = cuixian.name,
      data = card_data,
      cancelable = false,
      extra_data = extra_data,
    })
    data.to:addToPile(cuixian.name, result, true, cuixian.name, player)
  end,
})

--实测在目标死亡后也能随机获得摧先牌，暂不实现
cuixian:addEffect(fk.Damage, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if not player.dead and #data.to:getPile(cuixian.name) > 0 and data.card then
      local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      return effect_event and effect_event.data.card == data.card and
        effect_event.data.extra_data and effect_event.data.extra_data.cuixian and
        effect_event.data.extra_data.cuixian[1] == player and effect_event.data.extra_data.cuixian[2] == data.to
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = (#data.to:getPile(cuixian.name) + 1) // 2
    local cards = room:askToChooseCards(player, {
      target = target,
      min = n,
      max = n,
      flag = { card_data = { { cuixian.name, data.to:getPile(cuixian.name) } } },
      skill_name = cuixian.name,
      prompt = "#cuixian-prey::"..data.to.id..":"..n,
    })
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, cuixian.name, nil, true, player)
  end,
})

cuixian:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(cuixian.name) and #target:getPile(cuixian.name) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards1, cards2 = {}, {}
    for _, id in ipairs(target:getPile(cuixian.name)) do
      if Fk:getCardById(id).damage_type == nil then
        table.insert(cards1, id)
      else
        table.insert(cards2, id)
      end
    end
    local choices = {}
    if #cards1 > 0 then
      table.insert(choices, "cuixian_prey")
    end
    if #cards2 > 0 then
      table.insert(choices, "cuixian_duel")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = cuixian.name,
      prompt = "#cuixian-choice::"..target.id,
    })
    if choice == "cuixian_prey" then
      room:moveCardTo(cards1, Card.PlayerHand, player, fk.ReasonPrey, cuixian.name, nil, true, player)
    else
      room:moveCardTo(cards2, Card.PlayerHand, target, fk.ReasonPrey, cuixian.name, nil, true, target)
      if not target.dead then
        room:useVirtualCard("duel", nil, player, target, cuixian.name)
      end
    end
  end,
})

return cuixian
