local wansha = fk.CreateSkill {
  name = "ofl_ex__wansha",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_ex__wansha"] = "完杀",
  [":ofl_ex__wansha"] = "锁定技，你的回合内，不处于濒死状态的其他角色的红色基本牌均视为【杀】，且使用时你摸两张牌。",
}

wansha:addEffect("filter", {
  anim_type = "offensive",
  card_filter = function(self, card, player, isJudgeEvent)
    local current = Fk:currentRoom():getCurrent()

    return
      current and
      current ~= player and
      current:hasSkill(wansha.name) and
      not player.dying and
      card.type == Card.TypeBasic and
      card.color == Card.Red and
      (table.contains(player:getCardIds("h"), card.id) or isJudgeEvent)
  end,
  view_as = function(self, player, card)
    local c = Fk:cloneCard("slash", card.suit, card.number)
    c.skillName = wansha.name
    return c
  end,
})

wansha:addEffect(fk.CardUsing, {
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(wansha.name) and
      player.room:getCurrent() == player and
      table.contains(data.card.skillNames, wansha.name)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, wansha.name)
  end,
})

return wansha
