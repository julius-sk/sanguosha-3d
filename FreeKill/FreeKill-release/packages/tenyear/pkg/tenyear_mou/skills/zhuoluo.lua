
local zhuoluo = fk.CreateSkill {
  name = "zhuoluo",
}

Fk:loadTranslationTable{
  ["zhuoluo"] = "卓荦",
  [":zhuoluo"] = "你的回合外，当有未造成伤害的伤害牌进入弃牌堆时，你可以获得之，若你本回合因此获得的牌数超过你的体力值，你弃置一张非伤害牌。",

  ["#zhuoluo-invoke"] = "卓荦：你可以获得其中的伤害牌",
  ["#zhuoluo-discard"] = "卓荦：请弃置一张非伤害牌",
  ["@zhuoluo-turn"] = "卓荦",

  ["$zhuoluo1"] = "",
  ["$zhuoluo2"] = "",
}

zhuoluo:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhuoluo.name) and player.room.current ~= player then
      local cards = {}
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          if move.moveReason ~= fk.ReasonUse then
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId).is_damage_card and table.contains(player.room.discard_pile, info.cardId) then
                table.insertIfNeed(cards, info.cardId)
              end
            end
          else
            local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
            if use_event and not use_event.data.damageDealt then
              for _, info in ipairs(move.moveInfo) do
                if Fk:getCardById(info.cardId).is_damage_card and table.contains(player.room.discard_pile, info.cardId) then
                  table.insertIfNeed(cards, info.cardId)
                end
              end
            end
          end
        end
      end
      cards = player.room.logic:moveCardsHoldingAreaCheck(cards)
      if #cards > 0 then
        event:setCostData(self, { cards = cards })
        return true
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zhuoluo.name,
      prompt = "#zhuoluo-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    room:addPlayerMark(player, "@zhuoluo-turn", #cards)
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, zhuoluo.name, nil, false, player)
    if player:getMark("@zhuoluo-turn") > player.hp then
      cards = table.filter(player:getCardIds("he"), function (id)
        return not Fk:getCardById(id).is_damage_card and not player:prohibitDiscard(id)
      end)
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = zhuoluo.name,
        pattern = tostring(Exppattern{ id = cards }),
        prompt = "#zhuoluo-discard",
        cancelable = false,
      })
    end
  end,
})

return zhuoluo