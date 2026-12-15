
local kuizhu = fk.CreateSkill {
  name = "mobile__kuizhu",
}

Fk:loadTranslationTable{
  ["mobile__kuizhu"] = "溃诛",
  [":mobile__kuizhu"] = "有角色于你的回合内弃置牌后，你可以获得并使用其中一张【杀】（不计入次数且无次数限制），若未造成伤害，原拥有者失去1点体力。",

  ["#mobile__kuizhu-choose"] = "溃诛：你可以获得并使用其中一张【杀】，若未造成伤害，原拥有者失去1点体力",
  ["#mobile__kuizhu-slash"] = "溃诛：请使用此【杀】，若未造成伤害，%dest 失去1点体力",

  ["$mobile__kuizhu1"] = "东吴之主，岂是贪生怕死之辈？",
  ["$mobile__kuizhu2"] = "欺朕年幼？有胆，便一决雌雄！",
}

kuizhu:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(kuizhu.name) and player.room:getCurrent() == player then
      for _, move in ipairs(data) do
        if move.from and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand and Fk:getCardById(info.cardId).trueName == "slash" and
              table.contains(player.room.discard_pile, info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.from and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and Fk:getCardById(info.cardId).trueName == "slash" and
            table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(cards, info.cardId)
          end
        end
      end
    end
    local card = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      skill_name = kuizhu.name,
      pattern = tostring(Exppattern { id = cards }),
      prompt = "#mobile__kuizhu-choose",
      expand_pile = cards,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = event:getCostData(self).cards or {}
    local owner
    for _, move in ipairs(data) do
      if move.from and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and info.cardId == card[1] then
            owner = move.from
            break
          end
        end
        if owner then
          break
        end
      end
    end
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, kuizhu.name, nil, true, player)
    local use = room:askToUseRealCard(player, {
      skill_name = kuizhu.name,
      pattern = card,
      prompt = "#mobile__kuizhu-slash::"..owner.id,
      cancelable = false,
      extra_data = {
        bypass_times = true,
      },
    })
    if not (use and use.damageDealt) and not owner.dead then
      room:loseHp(owner, 1, kuizhu.name, player)
    end
  end,
})

return kuizhu
