
local jiyu = fk.CreateSkill {
  name = "ofl_shi__jiyul",
}

Fk:loadTranslationTable{
  ["ofl_shi__jiyul"] = "急御",
  [":ofl_shi__jiyul"] = "出牌阶段限一次，你可以弃置一张手牌，然后摸两张牌并展示之。"..
  "每阶段限两次，若你于此阶段使用了所有因此获得的牌，此技能可再次发动。",

  ["#ofl_shi__jiyul"] = "急御：弃置一张手牌，摸两张牌",
  ["@@ofl_shi__jiyul-phase"] = "急御",

  ["$ofl_shi__jiyul1"] = "三军既出，营为首务，安可不城以御乎？",
  ["$ofl_shi__jiyul2"] = "丞相英明一世，岂为此事所迷？",
  ["$ofl_shi__jiyul3"] = "丞相今与贼战，当即筑营寨，以御敌变也。",
}

jiyu:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#ofl_shi__jiyul",
  max_phase_use_time = 1,
  card_num = 1,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, jiyu.name, player, player)
    if player.dead then return end
    local cards = player:drawCards(2, jiyu.name, nil, "@@ofl_shi__jiyul-phase")
    cards = table.filter(cards, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #cards > 0 then
      player:showCards(cards)
    end
  end,
})

jiyu:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(jiyu.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local loseByUse = false
    local loseByOtherReason = false
    local card
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          card = Fk:getCardById(info.cardId)
          if card:getMark("@@ofl_shi__jiyul-phase") ~= 0 then
            room:setCardMark(card, "@@ofl_shi__jiyul-phase", 0)
            if move.moveReason == fk.ReasonUse then
              loseByUse = true
            else
              loseByOtherReason = true
            end
          end
        end
      end
    end
    if loseByOtherReason then
      for _, id in ipairs(player:getCardIds("h")) do
        room:setCardMark(Fk:getCardById(id), "@@ofl_shi__jiyul-phase", 0)
      end
    elseif loseByUse and table.every(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getMark("@@ofl_shi__jiyul-phase") == 0
    end) and player:getMark("ofl_shi__jiyul_reset-turn") < 2 then
      player:broadcastSkillInvoke(jiyu.name, 3)
      room:addPlayerMark(player, "ofl_shi__jiyul_reset-turn", 1)
      player:clearSkillHistory(jiyu.name)
    end
  end,
})

jiyu:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, id in ipairs(player:getCardIds("h")) do
    room:setCardMark(Fk:getCardById(id), "@@ofl_shi__jiyul-phase", 0)
  end
  room:setPlayerMark(player, "ofl_shi__jiyul_reset-turn", 0)
end)

return jiyu
