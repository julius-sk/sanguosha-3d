
local jiwu = fk.CreateSkill{
  name = "ty__jiwu",
}

Fk:loadTranslationTable{
  ["ty__jiwu"] = "极武",
  [":ty__jiwu"] = "出牌阶段，你可以将本回合进入弃牌堆的随机四张牌置于牌堆底并令一名其他角色选择一项："..
  "1.失去1点体力；2.将一张基本牌当【决斗】对你使用，此【决斗】伤害+1。",

  ["#ty__jiwu"] = "极武：令一名其他角色选择将一张基本牌当伤害+1的【决斗】对你使用，或其失去1点体力",
  ["#ty__jiwu-duel"] = "极武：将一张基本牌当伤害+1的【决斗】对 %src 使用，或点“取消”失去1点体力",

  ["$ty__jiwu1"] = "",
  ["$ty__jiwu2"] = "",

}

jiwu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ty__jiwu",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return #table.filter(player:getTableMark("ty__jiwu-turn"), function (id)
      return table.contains(Fk:currentRoom().discard_pile, id)
    end) >= 4
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = table.filter(player:getTableMark("ty__jiwu-turn"), function (id)
      return table.contains(Fk:currentRoom().discard_pile, id)
    end)
    if #cards < 4 then return end
    cards = room:tableRandomPick(cards, 4)
    room:moveCards({
      ids = cards,
      from = nil,
      toArea = Card.DrawPile,
      moveReason = fk.ReasonJustMove,
      skillName = jiwu.name,
      proposer = player,
      drawPilePosition = -1,
      moveVisible = true,
    })
    if target.dead then return end
      local use = room:askToUseVirtualCard(target, {
        name = "duel",
        skill_name = jiwu.name,
        prompt = "#ty__jiwu-duel:"..player.id,
        cancelable = true,
        extra_data = {
          exclusive_targets = { player.id },
        },
        card_filter = {
          n = 1,
          pattern = ".|.|.|.|.|basic",
        },
        skip = true,
      })
      if use then
        use.additionalDamage = 1
        room:useCard(use)
      else
        room:loseHp(target, 1, jiwu.name, player)
      end
  end,
})

jiwu:addEffect(fk.AfterCardsMove, {
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(jiwu.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    local cards = player:getTableMark("ty__jiwu-turn")
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          table.insertIfNeed(cards, info.cardId)
        end
      end
    end
    player.room:setPlayerMark(player, "ty__jiwu-turn", cards)
  end
})

jiwu:addAcquireEffect(function (self, player)
  local room = player.room
  local cards = {}
  room.logic:getEventsByRule(GameEvent.MoveCards, 1, function (e)
    for _, move in ipairs(e.data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          table.insertIfNeed(cards, info.cardId)
        end
      end
    end
  end, nil, Player.HistoryTurn)
  if #cards > 0 then
    room:setPlayerMark(player, "ty__jiwu-turn", cards)
  end
end)

return jiwu
