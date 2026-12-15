
local poxix = fk.CreateSkill {
  name = "poxix",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["poxix"] = "迫袭",
  [":poxix"] = "锁定技，你的牌因弃置进入弃牌堆时，若包含【杀】，你使用其中一张，此【杀】不计入次数且无距离次数限制，"..
  "且不能被手牌数小于等于你的角色响应。",

  ["#poxix-use"] = "迫袭：请使用其中一张【杀】（无距离次数限制，不能被手牌数小于等于你的角色响应）",

  ["$poxix1"] = "",
  ["$poxix2"] = "",
}

poxix:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(poxix.name) and player.room:getCurrent() == player then
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              Fk:getCardById(info.cardId).trueName == "slash" and
              table.contains(player.room.discard_pile, info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
            Fk:getCardById(info.cardId).trueName == "slash" and
            table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
    local use = room:askToUseRealCard(player, {
      skill_name = poxix.name,
      pattern = cards,
      prompt = "#poxix-use",
      cancelable = false,
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
      },
      expand_pile = cards,
      skip = true,
    })
    if use then
      use.disresponsiveList = table.filter(room.players, function (p)
        return p:getHandcardNum() <= player:getHandcardNum()
      end)
      room:useCard(use)
    end
  end,
})

return poxix
