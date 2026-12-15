
local ziyuan = fk.CreateSkill{
  name = "wzzz__ziyuan",
}

Fk:loadTranslationTable{
  ["wzzz__ziyuan"] = "资援",
  [":wzzz__ziyuan"] = "出牌阶段限一次，你可以交给一名其他角色任意张点数之和不大于13的牌并展示之，然后你摸一张牌，"..
  "若点数之和等于13，你令该角色回复1点体力。",

  ["#wzzz__ziyuan"] = "资援：将任意张牌交给一名角色并摸一张牌，若等于13其回复1点体力（当前点数%arg）",

  ["$wzzz__ziyuan1"] = "拿去花，别客气。",
  ["$wzzz__ziyuan2"] = "为义舍财，有何不可。",
}

ziyuan:addEffect("active", {
  anim_type = "support",
  prompt = function (self, player, selected_cards, selected_targets)
    local num = 0
    for _, id in ipairs(selected_cards) do
      num = num + Fk:getCardById(id).number
    end
    return "#wzzz__ziyuan:::"..num
  end,
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(ziyuan.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    local num = 0
    for _, id in ipairs(selected) do
      num = num + Fk:getCardById(id).number
    end
    return num + Fk:getCardById(to_select).number <= 13
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local num = 0
    for _, id in ipairs(effect.cards) do
      num = num + Fk:getCardById(id).number
    end
    room:moveCardTo(effect.cards, Card.PlayerHand, target, fk.ReasonGive, ziyuan.name, nil, false, player)
    local cards = table.filter(effect.cards, function (id)
      return table.contains(target:getCardIds("h"), id)
    end)
    if #cards > 0 then
      target:showCards(cards)
    end
    if not player.dead then
      player:drawCards(1, ziyuan.name)
    end
    if num == 13 and not target.dead then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = ziyuan.name,
      }
    end
  end,
})

return ziyuan
