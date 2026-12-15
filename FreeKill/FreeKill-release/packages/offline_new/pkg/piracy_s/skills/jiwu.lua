
local jiwu = fk.CreateSkill {
  name = "ofl__jiwu",
}

Fk:loadTranslationTable{
  ["ofl__jiwu"] = "极武",
  [":ofl__jiwu"] = "当你使用【杀】造成伤害时，目标角色选择一项：1.交给你一张牌；2.此【杀】对其与其他角色造成的伤害累计+1。",

  ["#ofl__jiwu-give"] = "极武：交给 %src 一张牌，否则此【杀】伤害+1",
}

jiwu:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(jiwu.name) and
      data.card and data.card.trueName == "slash" and
      not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local card = room:askToCards(data.to, {
      min_num = 1,
      max_num = 1,
      skill_name = jiwu.name,
      include_equip = true,
      cancelable = true,
      prompt = "#ofl__jiwu-give:"..player.id,
    })
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, jiwu.name, nil, false, data.to)
    else
      data:changeDamage(1)
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event and use_event.data.card == data.card then
        use_event.data.extra_data = use_event.data.extra_data or {}
        use_event.data.extra_data.ofl__jiwu = (use_event.data.extra_data.ofl__jiwu or 0) + 1
      end
    end
  end,

  can_refresh = function (self, event, target, player, data)
    if target == player and data.to ~= player then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      return use_event and use_event.data.card == data.card
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if use_event and use_event.data.card == data.card then
      use_event.data.extra_data = use_event.data.extra_data or {}
      data:changeDamage(use_event.data.extra_data.ofl__jiwu or 0)
    end
  end,
})

return jiwu
