
local luoyi = fk.CreateSkill{
  name = "wzzz__luoyi",
}

Fk:loadTranslationTable{
  ["wzzz__luoyi"] = "裸衣",
  [":wzzz__luoyi"] = "摸牌阶段开始前，你可以亮出牌堆顶的三张牌，然后你可以跳过摸牌阶段并获得其中所有基本牌、武器牌和【决斗】，"..
  "若如此做，直到你的下回合开始，你为伤害来源的【杀】和【决斗】造成的伤害+1，且当你使用的【杀】被【闪】抵消后，你可以摸一张牌。",

  ["@@wzzz__luoyi"] = "裸衣",
  ["#wzzz__luoyi-ask"] = "裸衣：是否跳过摸牌，获得其中的基本牌、武器和【决斗】，造成伤害+1？",
  ["#wzzz__luoyi-draw"] = "裸衣：你可以摸一张牌",

  ["$wzzz__luoyi1"] = "脱！",
  ["$wzzz__luoyi2"] = "谁来与我大战三百回合！",
}

luoyi:addEffect(fk.EventPhaseChanging, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luoyi.name) and data.phase == Player.Draw and not data.skipped
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cids = room:getNCards(3)
    room:turnOverCardsFromDrawPile(player, cids, luoyi.name)
    local cards = table.filter(cids, function(id)
      local card = Fk:getCardById(id)
      return card.type == Card.TypeBasic or card.sub_type == Card.SubtypeWeapon or card.name == "duel"
    end)
    if room:askToSkillInvoke(player, {
        skill_name = luoyi.name,
        prompt = "#wzzz__luoyi-ask",
      }) then
      room:obtainCard(player, cards, true, fk.ReasonJustMove, player)
      if not player.dead then
        room:addPlayerMark(player, "@@wzzz__luoyi")
      end
      data.skipped = true
    end
    room:cleanProcessingArea(cids)
  end,
})

luoyi:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@wzzz__luoyi", 0)
  end,
})

luoyi:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@wzzz__luoyi") > 0 and
      data.card and (data.card.trueName == "slash" or data.card.name == "duel") and
      player.room.logic:damageByCardEffect(false)
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

luoyi:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luoyi.name) and
      player:getMark("@@wzzz__luoyi") > 0 and data.card.trueName == "slash"
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = luoyi.name,
      prompt = "#wzzz__luoyi-draw",
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, luoyi.name)
  end,
})

return luoyi
