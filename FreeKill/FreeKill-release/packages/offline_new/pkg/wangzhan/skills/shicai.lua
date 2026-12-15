
local shicai = fk.CreateSkill {
  name = "wzzz__shicai",
}

Fk:loadTranslationTable{
  ["wzzz__shicai"] = "恃才",
  [":wzzz__shicai"] = "你的回合内，当你使用一张牌结算结束后，若此牌与你本回合使用过的牌类型均不同（延时锦囊除外），你可以此牌置于牌堆顶，然后摸一张牌。",

  ["@wzzz__shicai-turn"] = "恃才",

  ["$wzzz__shicai1"] = "才学满溢，有恃无恐！",
  ["$wzzz__shicai2"] = "袁本初若信我，怎会如此！",
}

shicai:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(shicai.name) and player.room:getCurrent() == player then
      local card_type = data.card.type
      local room = player.room
      if card_type == Card.TypeEquip then
        if not table.contains(player:getCardIds("e"), data.card:getEffectiveId()) then return end
      else
        if room:getCardArea(data.card) ~= Card.Processing then return end
      end
      local logic = room.logic
      local use_event = logic:getCurrentEvent()
      local mark_name = "wzzz__shicai_" .. data.card:getTypeString() .. "-turn"
      local mark = player:getMark(mark_name)
      if mark == 0 then
        logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
          local use = e.data
          if use.from == player and use.card.type == card_type and use.card.sub_type ~= Card.SubtypeDelayedTrick then
            mark = e.id
            room:setPlayerMark(player, mark_name, mark)
            return true
          end
        end, Player.HistoryTurn)
      end
      return mark == use_event.id
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shicai.name,
      prompt = "#shicai-invoke:::"..data.card:toLogString()
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local toPut = data.card:isVirtual() and data.card.subcards or { data.card.id }
    if #toPut > 1 then
      toPut = room:askToGuanxing(player, {
        cards = toPut,
        top_limit = { #toPut, #toPut },
        bottom_limit = { 0, 0 },
        skill_name = shicai.name,
        skip = true,
      }).top
      toPut = table.reverse(toPut)
    end
    room:moveCardTo(toPut, Card.DrawPile, nil, fk.ReasonPut, shicai.name, nil, true)
    if not player.dead then
      player:drawCards(1, shicai.name)
    end
  end,
})

shicai:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(shicai.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "@wzzz__shicai-turn", data.card:getTypeString().."_char")
  end,
})

return shicai
