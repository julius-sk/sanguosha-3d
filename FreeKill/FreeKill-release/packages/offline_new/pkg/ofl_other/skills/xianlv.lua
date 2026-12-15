
local xianlv = fk.CreateSkill {
  name = "xianlv",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["xianlv"] = "贤虑",
  [":xianlv"] = "<a href='ctzy__confront'>对弈技</a>，出牌阶段限一次，你可以弃置所有手牌，然后获得弃牌堆中的一张锦囊牌。",

  ["#xianlv"] = "贤虑：弃置所有手牌，获得弃牌堆中的一张锦囊牌",
}

xianlv:addEffect("active", {
  anim_type = "drawcard",
  card_num = 0,
  target_num = 0,
  prompt = "#xianlv",
  can_use = function(self, player)
    return #Fk:currentRoom().alive_players == 2 and
      player:usedSkillTimes(xianlv.name, Player.HistoryPhase) == 0 and
      table.find(player:getCardIds("h"), function(id)
        return not player:prohibitDiscard(id)
      end)
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    player:throwAllCards("h", xianlv.name)
    if player.dead then return end
    local cards = table.filter(room.discard_pile, function (id)
      return Fk:getCardById(id).type == Card.TypeTrick
    end)
    if #cards > 0 then
      local card = room:askToChooseCard(player, {
        target = player,
        flag = { card_data = { { "pile_discard", cards } } },
        skill_name = xianlv.name,
      })
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, xianlv.name, nil, false, player)
    end
  end,
})

return xianlv
