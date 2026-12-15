-- General: tj006__jiexuchu (界许褚)  Skill: tj006__luoyi (裸衣)
-- adapted from standard_ex/pkg/general/skills/luoyi.lua (GPL-3.0)

Fk:loadTranslationTable{
  ["tj006__luoyi"] = "裸衣",
  [":tj006__luoyi"] = "摸牌阶段开始前，你可以亮出牌堆顶的三张牌，然后你可以跳过摸牌阶段并获得其中的基本牌、武器牌或【决斗】。若如此做，直到你的下个回合开始，你为伤害来源的【杀】或【决斗】造成的伤害+1。",

  ["@@tj006__luoyi"] = "裸衣",
  ["#tj006__luoyi-ask"] = "裸衣：是否跳过摸牌，获得其中的基本牌、武器和【决斗】，造成伤害+1？",

}

local luoyi = fk.CreateSkill{
  name = "tj006__luoyi",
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
        prompt = "#tj006__luoyi-ask",
      }) then
      room:obtainCard(player, cards, true, fk.ReasonJustMove, player)
      if not player.dead then
        room:addPlayerMark(player, "@@tj006__luoyi")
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
    player.room:setPlayerMark(player, "@@tj006__luoyi", 0)
  end,
})

luoyi:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj006__luoyi") > 0 and
      data.card and (data.card.trueName == "slash" or data.card.name == "duel") and
      player.room.logic:damageByCardEffect(false)
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

-- AI: revealing is free (first ask); skip the draw phase only when at least two of the revealed cards
-- can be taken (beats drawing 2)
luoyi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if ai.data[2] ~= "#tj006__luoyi-ask" then return true end
    local n = #table.filter(ai.room.processing_area, function(id)
      local card = Fk:getCardById(id)
      return card.type == Card.TypeBasic or card.sub_type == Card.SubtypeWeapon or card.name == "duel"
    end)
    return n >= 2
  end,
})

return luoyi
