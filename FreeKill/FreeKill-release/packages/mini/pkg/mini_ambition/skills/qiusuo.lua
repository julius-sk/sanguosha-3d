
local qiusuo = fk.CreateSkill {
  name = "mini__qiusuo",
}

Fk:loadTranslationTable{
  ["mini__qiusuo"] = "求索",
  [":mini__qiusuo"] = "你的首个回合开始时，你获得一张点数为2的牌。当你失去以此法获得的牌时，从牌堆或弃牌堆中获得一张点数比此牌大1的非装备牌，"..
  "然后若你本回合已因此获得过至少三张牌，则你不能使用、打出、弃置此牌，直到本回合结束。若你未因此获得牌，你的手牌上限改为无限。",

  ["@@mini__qiusuo-inhand"] = "求索",

  ["$mini__qiusuo1"] = "若见真经一字，可解千万迷津。",
  ["$mini__qiusuo2"] = "生死本空，唯大法永世不灭。",
}

qiusuo:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qiusuo.name) and
      player:getMark(qiusuo.name) == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local card = room:getCardsFromPileByRule(".|2")
    room:setPlayerMark(player, qiusuo.name, 2)
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, qiusuo.name, nil, false, player, "@@mini__qiusuo-inhand")
    else
      room:setPlayerMark(player, "mini__qiusuo_infinite", 1)
    end
  end,
})

qiusuo:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(qiusuo.name) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard:getMark("@@mini__qiusuo-inhand") > 0 then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, qiusuo.name, 1)
    local card = room:getCardsFromPileByRule(".|"..player:getMark(qiusuo.name).."|.|.|.|^equip", 1, "allPiles")
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, qiusuo.name, nil, false, player, "@@mini__qiusuo-inhand")
      if not player.dead and player:usedSkillTimes(qiusuo.name, Player.HistoryTurn) > 2 then
        room:addTableMarkIfNeed(player, "mini__qiusuo-turn", card[1])
      end
    else
      room:setPlayerMark(player, "mini__qiusuo_infinite", 1)
    end
  end,
})

qiusuo:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return table.contains(player:getTableMark("mini__qiusuo-turn"), card:getEffectiveId())
  end,
  prohibit_response = function (self, player, card)
    return table.contains(player:getTableMark("mini__qiusuo-turn"), card:getEffectiveId())
  end,
  prohibit_discard = function (self, player, card)
    return table.contains(player:getTableMark("mini__qiusuo-turn"), card:getEffectiveId())
  end,
})

qiusuo:addEffect("maxcards", {
  correct_func = function (self, player)
    if player:getMark("mini__qiusuo_infinite") > 0 then
      return 999
    end
  end,
})

return qiusuo
