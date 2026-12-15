local juxiang = fk.CreateSkill {
  name = "ofl_ex__juxiang",
}

Fk:loadTranslationTable{
  ["ofl_ex__juxiang"] = "巨象",
  [":ofl_ex__juxiang"] = "当一名角色使用【南蛮入侵】时，若使用者不为你，此牌对你无效且你于结算后获得之；"..
  "否则你可以令此牌对体力值大于你的角色造成的伤害+1。",

  ["#ofl_ex__juxiang-invoke"] = "巨象：是否令此【南蛮入侵】对体力值大于你的角色伤害+1？",
}

juxiang:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(juxiang.name) and data.card.name == "savage_assault"
  end,
  on_cost = function (self, event, target, player, data)
    if target == player then
      return player.room:askToSkillInvoke(player, {
        skill_name = juxiang.name,
        prompt = "#ofl_ex__juxiang-invoke",
      })
    else
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    if target == player then
      data.extra_data = data.extra_data or {}
      data.extra_data.ofl_ex__juxiang_damage = player
    else
      data:setNullified(player)
      data.extra_data = data.extra_data or {}
      data.extra_data.ofl_ex__juxiang = player
    end
  end,
})

juxiang:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.extra_data and data.extra_data.ofl_ex__juxiang == player and not player.dead and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, juxiang.name)
  end,
})

juxiang:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if data.card and data.card.name == "savage_assault" then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event and use_event.data.extra_data and use_event.data.extra_data.ofl_ex__juxiang_damage == player then
        return player.hp < data.to.hp
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return juxiang
