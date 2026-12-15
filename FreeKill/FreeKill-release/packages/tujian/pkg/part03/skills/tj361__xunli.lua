-- General: tj361__jiejiping (界吉平)  Skill: 询疠
-- adapted from tenyear/pkg/tenyear_huicui/skills/xunli.lua (FreeKill community package, GPL-3.0)

local tj361__xunli = fk.CreateSkill {
  name = "tj361__xunli",
  derived_piles = "tj361__li",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj361__xunli"] = "询疠",
  [":tj361__xunli"] = "锁定技，当黑色牌因弃置而置入弃牌堆时，你将这些牌置于你的武将牌上，称为“疠”（至多9张）；出牌阶段开始时，你选择任意张黑色手牌替换等量的“疠”。",

  ["tj361__li"] = "疠",
  ["#tj361__xunli-exchange"] = "询疠：用黑色手牌交换等量的“疠”",

}

tj361__xunli:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj361__xunli.name) and #player:getPile("tj361__li") < 9 and player:getMark("tj361__lieyi_using-phase") == 0 then
      local ids = {}
      for _, move in ipairs(data) do
        if move.moveReason == fk.ReasonDiscard and move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if Fk:getCardById(info.cardId).color == Card.Black and
              table.contains(player.room.discard_pile, info.cardId) then
              table.insert(ids, info.cardId)
            end
          end
        end
      end
      ids = player.room.logic:moveCardsHoldingAreaCheck(ids)
      if #ids > 0 then
        event:setCostData(self, {cards = ids})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local ids = event:getCostData(self).cards
    local n = 9 - #player:getPile("tj361__li")
    if n < #ids then
      ids = table.slice(ids, 1, n + 1)
    end
    player:addToPile("tj361__li", ids, true, tj361__xunli.name)
  end,
})

tj361__xunli:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj361__xunli.name) and player.phase == Player.Play and
      not player:isKongcheng() and #player:getPile("tj361__li") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).color == Card.Black
    end)
    local cids = room:askToArrangeCards(player, {
      skill_name = tj361__xunli.name,
      card_map = {
        "tj361__li", player:getPile("tj361__li"),
        "$Hand", cards,
      },
      prompt = "#tj361__xunli-exchange",
      cancelable = true,
    })
    room:swapCardsWithPile(player, cids[1], cids[2], tj361__xunli.name, "tj361__li")
  end,
})

return tj361__xunli
