
local huwei = fk.CreateSkill {
  name = "ofl__huwei",
  tags = { Skill.Compulsory },
  derived_piles = "ofl__huwei_pile",
}

Fk:loadTranslationTable{
  ["ofl__huwei"] = "虎威",
  [":ofl__huwei"] = "锁定技，回合开始时，你亮出牌堆顶一张牌，若此牌为红色，你获得之且本回合使用【杀】次数上限+1；"..
  "若此牌为黑色，将之置于你的武将牌上，称为“骤”，然后若你有三张花色相同的“骤”，你移去所有“骤”，令一名其他角色弃置装备区内所有牌，其减2点体力上限。",

  ["ofl__huwei_pile"] = "骤",
  ["#ofl__huwei-choose"] = "虎威：令一名角色弃置所有装备并减2点体力上限！",
}

huwei:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huwei.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:getNCards(1)
    room:turnOverCardsFromDrawPile(player, card, huwei.name)
    if Fk:getCardById(card[1]).color == Card.Red then
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-turn", 1)
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, huwei.name, nil, true, player)
    elseif Fk:getCardById(card[1]).color == Card.Black then
      player:addToPile("ofl__huwei_pile", card, true, huwei.name, player)
      if #player:getPile("ofl__huwei_pile") < 3 then return end
      local count = { 0, 0, 0, 0 }
      for _, id in ipairs(player:getPile("ofl__huwei_pile")) do
        local suit = Fk:getCardById(id).suit
        if suit > 0 then
          count[suit] = count[suit] + 1
        end
      end
      if table.find(count, function (n)
        return n > 2
      end) then
        room:moveCardTo(player:getPile("ofl__huwei_pile"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, huwei.name, nil, true, player)
        if player.dead or #room:getOtherPlayers(player, false) == 0 then return end
        local to = room:askToChoosePlayers(player, {
          targets = room:getOtherPlayers(player, false),
          min_num = 1,
          max_num = 1,
          prompt = "#ofl__huwei-choose",
          skill_name = huwei.name,
          cancelable = false,
        })[1]
        to:throwAllCards("e", huwei.name)
        if not to.dead then
          room:changeMaxHp(to, -2)
        end
      end
    else
      room:cleanProcessingArea(card)
    end
  end,
})

return huwei
