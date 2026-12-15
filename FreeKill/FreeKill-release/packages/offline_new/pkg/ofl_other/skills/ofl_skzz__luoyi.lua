
local luoyi = fk.CreateSkill{
  name = "ofl_skzz__luoyi",
}

Fk:loadTranslationTable{
  ["ofl_skzz__luoyi"] = "裸衣",
  [":ofl_skzz__luoyi"] = "摸牌阶段开始时，你亮出牌堆顶五张牌，你可以获得其中的基本牌、武器牌和【决斗】。"..
  "若如此做，你放弃摸牌，然后以你为伤害来源的【杀】或【决斗】造成的伤害+1，直到你的下回合开始。",

  ["@@ofl_skzz__luoyi"] = "裸衣",
  ["#ofl_skzz__luoyi-ask"] = "裸衣：是否放弃摸牌，获得其中的基本牌、武器和【决斗】，造成伤害+1？",

  ["$ofl_skzz__luoyi1"] = "大丈夫，自当赤膊相见！",
  ["$ofl_skzz__luoyi2"] = "阳刚才是男人的浪漫！",
}

luoyi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luoyi.name) and data.phase == Player.Draw and
      not data.phase_end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cids = room:getNCards(5)
    room:turnOverCardsFromDrawPile(player, cids, luoyi.name)
    local cards = table.filter(cids, function(id)
      local card = Fk:getCardById(id)
      return card.type == Card.TypeBasic or card.sub_type == Card.SubtypeWeapon or card.name == "duel"
    end)
    if room:askToSkillInvoke(player, {
        skill_name = luoyi.name,
        prompt = "#ofl_skzz__luoyi-ask",
      }) then
      room:obtainCard(player, cards, true, fk.ReasonJustMove, player)
      if not player.dead then
        room:addPlayerMark(player, "@@ofl_skzz__luoyi")
      end
      data.phase_end = true
    end
    room:cleanProcessingArea(cids)
  end,
})

luoyi:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@ofl_skzz__luoyi", 0)
  end,
})

luoyi:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@ofl_skzz__luoyi") > 0 and
      data.card and (data.card.trueName == "slash" or data.card.name == "duel") and
      player.room.logic:damageByCardEffect(false)
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return luoyi
