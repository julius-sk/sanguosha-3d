-- General: 吴范 (tj259__wufan) / Skill: 奋音
-- adapted from tenyear/pkg/tenyear_huicui/skills/fenyin.lua
local fenyin = fk.CreateSkill {
  name = "tj259__fenyin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj259__fenyin"] = "奋音",
  [":tj259__fenyin"] = "锁定技，你的回合内，当一张牌进入弃牌堆后，若此回合内没有此花色的牌进入过弃牌堆，你摸一张牌。",


}

fenyin:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(fenyin.name) and player.room:getCurrent() == player then
      local mark = player:getTableMark("tj259__fenyin-turn")
      if #mark > 3 then return false end
      local suits = {}
      local suit = Card.NoSuit
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            suit = Fk:getCardById(info.cardId).suit
            if suit ~= Card.NoSuit and not table.contains(mark, suit) then
              table.insertIfNeed(suits, suit)
            end
          end
        end
      end
      if #suits > 0 then
        event:setCostData(self, {choice = suits})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local suits = event:getCostData(self).choice
    local mark = player:getTableMark("tj259__fenyin-turn")
    table.insertTable(mark, suits)
    player.room:setPlayerMark(player, "tj259__fenyin-turn", mark)
    player:drawCards(#suits, fenyin.name)
  end,
})

return fenyin
