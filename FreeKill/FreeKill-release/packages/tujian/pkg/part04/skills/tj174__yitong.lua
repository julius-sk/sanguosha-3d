-- General: 庞凤衣 (tj174__pangfengyi)
-- Skill: 异瞳 (tj174__yitong)
-- adapted from tenyear/pkg/tenyear_sp/skills/yitong.lua

local yitong = fk.CreateSkill{
  name = "tj174__yitong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj174__yitong"] = "异瞳",
  [":tj174__yitong"] = "锁定技，游戏开始时，你选择一种花色。当此种花色的牌每回合第一次因使用而置入弃牌堆后，你随机获得其他每种花色的牌各一张。",

  ["@tj174__yitong"] = "异瞳",
  ["#tj174__yitong-suit"] = "异瞳：请选择一种花色",
}

yitong:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "@tj174__yitong", 0)
end)

yitong:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yitong.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suit = room:askToChoice(player, {
      choices = { "log_spade", "log_heart", "log_club", "log_diamond" },
      skill_name = yitong.name,
      prompt = "#tj174__yitong-suit",
    })
    room:setPlayerMark(player, "@tj174__yitong", suit)
  end,
})

yitong:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(yitong.name) and player:getMark("@tj174__yitong") ~= 0 and
      player:getMark("tj174__yitong_used-turn") == 0 then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonUse then
          for _, info in ipairs(move.moveInfo) do
            if Fk:getCardById(info.cardId):getSuitString(true) == player:getMark("@tj174__yitong") then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj174__yitong_used-turn", 1)
    local all_suits = { "log_spade", "log_heart", "log_club", "log_diamond" }
    table.removeOne(all_suits, player:getMark("@tj174__yitong"))
    local cards, visible = {}, false
    for _, suit in ipairs(all_suits) do
      local pattern = ".|.|"..string.sub(suit, 5)
      local card = room:getCardsFromPileByRule(pattern, 1, "drawPile")
      if #card > 0 then
        table.insert(cards, card[1])
      else
        card = room:getCardsFromPileByRule(pattern, 1, "discardPile")
        if #card > 0 then
          table.insert(cards, card[1])
          visible = true
        end
      end
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, yitong.name, nil, visible, player)
    end
  end,
})

return yitong
