
local langxi = fk.CreateSkill {
  name = "cqym__langxi",
}

Fk:loadTranslationTable{
  ["cqym__langxi"] = "狼袭",
  [":cqym__langxi"] = "准备阶段，你可以亮出牌堆顶的一张牌，若此牌为基本牌/装备牌，你对一名体力不大于你的其他角色造成1/2点伤害，"..
  "否则你获得此牌。",

  ["#cqym__langxi-invoke"] = "狼袭：亮出牌堆顶的一张牌，根据类别执行效果",
  ["#cqym__langxi-choose"] = "狼袭：对一名体力值不大于你的角色造成%arg点伤害",

  ["$cqym__langxi1"] = "狼出西凉，必将宰割天下。",
  ["$cqym__langxi2"] = "侵掠如火，八日可陷长安。",
}

langxi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(langxi.name) and player.phase == Player.Start
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = langxi.name,
      prompt = "#cqym__langxi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:getNCards(1)
    room:turnOverCardsFromDrawPile(player, card, langxi.name)
    local type = Fk:getCardById(card[1]).type
    if type == Card.TypeBasic or type == Card.TypeEquip then
      local targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return p.hp <= player.hp
      end)
      if #targets == 0 then
        room:cleanProcessingArea(card)
        return
      end
      local n = type == Card.TypeBasic and 1 or 2
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#cqym__langxi-choose:::"..n,
        skill_name = langxi.name,
        cancelable = false,
      })[1]
      room:damage({
        from = player,
        to = to,
        damage = n,
        skillName = langxi.name,
      })
    else
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, langxi.name, nil, true, player)
    end
  end,
})

return langxi
