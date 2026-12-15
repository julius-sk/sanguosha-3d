local hongshan = fk.CreateSkill({
  name = "mrss__hongshan",
})

Fk:loadTranslationTable{
  ["mrss__hongshan"] = "虹闪",
  [":mrss__hongshan"] = "当伤害牌未对你造成伤害时/当你造成伤害时，你可以获得使用者/受伤角色的一张手牌。",

  ["#mrss__hongshan-invoke"] = "虹闪：你可以获得 %dest 的一张手牌",
}

hongshan:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(hongshan.name) and
      data.card.is_damage_card and table.contains(data.tos, player) and
      not (data.damageDealt and data.damageDealt[player]) and
      not target:isKongcheng()
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = hongshan.name,
      prompt = "#mrss__hongshan-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = hongshan.name,
    })
    room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, hongshan.name, nil, false, player)
  end,
})

hongshan:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hongshan.name) and
      data.to ~= player and not data.to:isKongcheng()
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = hongshan.name,
      prompt = "#mrss__hongshan-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = data.to,
      flag = "h",
      skill_name = hongshan.name,
    })
    room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, hongshan.name, nil, false, player)
  end,
})

return hongshan
