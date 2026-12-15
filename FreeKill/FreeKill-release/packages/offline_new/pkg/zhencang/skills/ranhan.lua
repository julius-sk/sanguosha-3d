
local ranhan = fk.CreateSkill {
  name = "ranhan",
}

Fk:loadTranslationTable{
  ["ranhan"] = "染瀚",
  [":ranhan"] = "出牌阶段限一次，你可以弃置场上任意张花色各不同的牌，然后从游戏外将<a href=':huhai_brush'>【湖海笔】</a>置入你的装备区。",

  ["#ranhan"] = "染瀚：弃置场上任意张花色各不同的牌，将【湖海笔】置入你的装备区",
}

ranhan:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#ranhan",
  min_card_num = 1,
  target_num = 0,
  expand_pile = function (self, player)
    return player:getCardIds("j")
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(ranhan.name, Player.HistoryPhase) == 0
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return table.contains(player:getCardIds("ej"), to_select) and not player:prohibitDiscard(to_select) and
      not table.find(selected, function (id)
        return Fk:getCardById(id):compareSuitWith(Fk:getCardById(to_select))
      end)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, ranhan.name, player, player)
    if player.dead then return end
    local id = room:getBanner(ranhan.name)[1]
    if room:getCardArea(id) == Card.Void and player:canMoveCardIntoEquip(id, false) then
      room:setCardMark(Fk:getCardById(id), MarkEnum.DestructOutMyEquip, 1)
      room:moveCardIntoEquip(player, id, ranhan.name, false, player)
    end
  end,
})

ranhan:addAcquireEffect(function (self, player, is_start)
  local room = player.room
  if not room:setBanner(ranhan.name) then
    room:setBanner(ranhan.name, { room:printCard("huhai_brush", Card.Spade, 5).id })
  end
end)

return ranhan
