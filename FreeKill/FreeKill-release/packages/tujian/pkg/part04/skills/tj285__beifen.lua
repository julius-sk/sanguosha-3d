-- General: 乐蔡文姬 (tj285__lecaiwenji)
-- Skill: 悲愤 (tj285__beifen)
-- adapted from tenyear/pkg/tenyear_huicui/skills/beifen.lua

local beifen = fk.CreateSkill{
  name = "tj285__beifen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj285__beifen"] = "悲愤",
  [":tj285__beifen"] = "锁定技，当你失去“胡笳”后，你获得与手中“胡笳”花色均不同的牌各一张。你手牌中“胡笳”少于其他牌时，你使用牌无距离和次数限制。",
}

local record = "tj285__shuangjia"
local card_mark = "@@tj285__shuangjia-inhand"

---@param player Player
local function fewerHujia(player)
  return player:getHandcardNum() > 2 * #table.filter(player:getCardIds("h"), function(id)
    return Fk:getCardById(id):getMark(card_mark) > 0
  end)
end

beifen:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(beifen.name) and #player:getTableMark(record) > 0 then
      local mark = player:getTableMark(record)
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand and table.contains(mark, info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = { "heart", "diamond", "spade", "club" }
    for _, id in ipairs(player:getCardIds("h")) do
      local card = Fk:getCardById(id)
      if card:getMark(card_mark) > 0 then
        table.removeOne(suits, card:getSuitString())
      end
    end
    if #suits == 0 then return end
    local cards = {}
    for _, suit in ipairs(suits) do
      table.insertTable(cards, room:getCardsFromPileByRule(".|.|"..suit))
    end
    if #cards > 0 then
      room:moveCards({
        ids = cards,
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonJustMove,
        proposer = player,
        skillName = beifen.name,
      })
    end
  end,
})

beifen:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return player == target and player:hasSkill(beifen.name) and fewerHujia(player)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

beifen:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and player:hasSkill(beifen.name) and fewerHujia(player)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and player:hasSkill(beifen.name) and fewerHujia(player)
  end,
})

return beifen
