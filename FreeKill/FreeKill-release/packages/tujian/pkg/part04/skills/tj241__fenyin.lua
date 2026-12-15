-- General: 谋留赞 (tj241__mouliuzan)
-- Skill: 奋音 (tj241__fenyin)
-- adapted from tenyear/pkg/tenyear_huicui/skills/fenyin.lua

local fenyin = fk.CreateSkill{
  name = "tj241__fenyin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj241__fenyin"] = "奋音",
  [":tj241__fenyin"] = "锁定技，你的回合内，当一张牌进入弃牌堆后，若此回合内没有此花色的牌进入过弃牌堆，你摸一张牌。你的回合外，当你的一张牌进入弃牌堆后，若此回合内没有此花色的你的牌进入过弃牌堆，你摸一张牌。",

  ["@tj241__fenyin-turn"] = "奋音",
}

local mark_name = "@tj241__fenyin-turn"

fenyin:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(fenyin.name) then return end
    local room = player.room
    local mark = player:getTableMark(mark_name)
    if #mark > 3 then return false end
    local my_turn = room.current == player
    local suits = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        -- outside own turn only the player's own cards count
        local mine = my_turn or move.from == player
        if not mine and (move.moveReason == fk.ReasonUse or move.moveReason == fk.ReasonResponse) then
          local e = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true) or
            room.logic:getCurrentEvent():findParent(GameEvent.RespondCard, true)
          mine = e ~= nil and e.data.from == player
        end
        if mine then
          for _, info in ipairs(move.moveInfo) do
            if my_turn or move.from ~= player or
              info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              local card = Fk:getCardById(info.cardId)
              if card.suit ~= Card.NoSuit and not table.contains(mark, card:getSuitString(true)) then
                table.insertIfNeed(suits, card:getSuitString(true))
              end
            end
          end
        end
      end
    end
    if #suits > 0 then
      event:setCostData(self, { choice = suits })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local suits = event:getCostData(self).choice
    local mark = player:getTableMark(mark_name)
    table.insertTableIfNeed(mark, suits)
    player.room:setPlayerMark(player, mark_name, mark)
    player:drawCards(#suits, fenyin.name)
  end,
})

return fenyin
