
local manshou = fk.CreateSkill {
  name = "manshou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["manshou"] = "蛮首",
  [":manshou"] = "锁定技，你受到伤害后，你获得一张【杀】；其他角色可以打出非装备牌抵消你使用的【杀】。",

  ["#manshou-ask"] = "%src 对你使用了【杀】，请打出一张非装备牌",

  ["$manshou1"] = "",
  ["$manshou2"] = "",
}

manshou:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_use = function (self, event, target, player, data)
    local room = player.room
    local card = room:getCardsFromPileByRule("slash")
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, manshou.name, nil, false, player)
  end,
})

manshou:addEffect(fk.PreCardEffect, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return data.to ~= player and player:hasSkill(manshou.name) and
      data.from == player and data.card.trueName == "slash"
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local respond = room:askToResponse(data.to, {
      skill_name = "jink",
      pattern = ".|.|.|.|.|^equip",
      prompt = "#manshou-ask:"..player.id,
      cancelable = true,
      event_data = data,
    })
    if respond then
      room:responseCard(respond)
      if not respond.nullified then
        data.isCancellOut = true
      end
      return
    end
    data:setUnoffsetable(data.to)
  end,
})

return manshou
