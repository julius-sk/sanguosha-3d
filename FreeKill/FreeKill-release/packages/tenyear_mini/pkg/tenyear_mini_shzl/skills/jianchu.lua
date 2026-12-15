
local jianchu = fk.CreateSkill{
  name = "ty_m__jianchu",
}

Fk:loadTranslationTable {
  ["ty_m__jianchu"] = "鞬出",
  [":ty_m__jianchu"] = "当你使用【杀】指定一名角色为目标后，你可以弃置其一张牌，若以此法弃置的牌："..
  "不是基本牌，此【杀】不能被其响应；不是装备牌，此【杀】伤害+1；不是锦囊牌，该角色受到伤害后获得此【杀】。",

  ["#ty_m__jianchu-invoke"] = "鞬出：你可以弃置 %dest 一张牌",

  ["$ty_m__jianchu1"] = "",
  ["$ty_m__jianchu2"] = "",
}

jianchu:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jianchu.name) and
      data.card.trueName == "slash" and not data.to:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = jianchu.name,
      prompt = "#ty_m__jianchu-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    if to:isNude() then return end
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = jianchu.name,
    })
    local card = Fk:getCardById(id)
    room:throwCard(id, jianchu.name, to, player)
    if card.type ~= Card.TypeBasic then
      data:setDisresponsive(data.to)
    end
    if card.type ~= Card.TypeEquip then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
    if card.type ~= Card.TypeTrick then
      data.extra_data = data.extra_data or {}
      data.extra_data.ty_m__jianchu = data.extra_data.ty_m__jianchu or {}
      table.insertIfNeed(data.extra_data.ty_m__jianchu, data.to)
    end
  end,
})

jianchu:addEffect(fk.Damaged, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if not player.dead and data.card and data.card.trueName == "slash" and
      player.room:getCardArea(data.card) == Card.Processing then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      return use_event and use_event.data.card == data.card and
        use_event.data.extra_data and table.contains(use_event.data.extra_data.ty_m__jianchu or {}, player)
    end
  end,
  on_use = function (self, event, target, player, data)
    player.room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, jianchu.name, nil, true)
  end,
})

return jianchu