
local jieqing = fk.CreateSkill {
  name = "jieqing",
}

Fk:loadTranslationTable{
  ["jieqing"] = "竭情",
  [":jieqing"] = "你可以跳过摸牌阶段，令一名其他角色从牌堆或弃牌堆中获得你指定的两种类型的牌各一张。",

  ["#jieqing-choose"] = "竭情：跳过摸牌阶段，令一名角色获得你指定的两种类型的牌各一张",

  ["#jieqing1"] = "",
  ["#jieqing2"] = "",
}

jieqing:addAuxActiveSkill("#jieqing_active", {
  card_num = 0,
  target_num = 1,
  interaction = UI.CheckBox { choices = { "basic", "trick", "equip" }, min_num = 2, max_num = 2 },
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
})

jieqing:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieqing.name) and player.phase == Player.Draw and
      not data.phase_end and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#jieqing_active",
      prompt = "#jieqing-choose",
      cancelable = true,
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choices = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.phase_end = true
    local to = event:getCostData(self).tos[1]
    local choices = event:getCostData(self).choices
    local cards = room:getCardsFromPileByRule(".|.|.|.|.|"..choices[1], 1, "allPiles")
    table.insertTable(cards, room:getCardsFromPileByRule(".|.|.|.|.|"..choices[2], 1, "allPiles"))
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonJustMove, jieqing.name, nil, false, player)
    end
  end,
})

return jieqing
