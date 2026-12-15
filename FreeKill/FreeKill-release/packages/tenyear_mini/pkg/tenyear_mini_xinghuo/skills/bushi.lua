
local bushi = fk.CreateSkill{
  name = "ty_m__bushi",
}

Fk:loadTranslationTable{
  ["ty_m__bushi"] = "布施",
  [":ty_m__bushi"] = "当你受到或对其他角色造成1点伤害，你可以交给受伤的角色一张“米”。",

  ["#ty_m__bushi-give"] = "布施：你可以交给 %dest 一张“米”",

  ["$ty_m__bushi1"] = "",
  ["$ty_m__bushi2"] = "",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = bushi.name,
      cancelable = true,
      pattern = ".|.|.|zhanglu_mi",
      prompt = "#ty_m__bushi-give::"..data.to.id,
      expand_pile = "zhanglu_mi",
    })
    if #card > 0 then
      event:setCostData(self, { tos = { data.to }, cards = card })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, data.to, fk.ReasonGive, bushi.name, nil, false, player)
  end,
}

bushi:addEffect(fk.Damage, {
  anim_type = "support",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(bushi.name) and
      #player:getPile("zhanglu_mi") > 0 and
      data.to ~= player and not data.to.dead
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

bushi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(bushi.name) and
      #player:getPile("zhanglu_mi") > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

return bushi
