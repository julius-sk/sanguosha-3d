
local qingjian = fk.CreateSkill{
  name = "wzzz__qingjian",
}

Fk:loadTranslationTable{
  ["wzzz__qingjian"] = "清俭",
  [":wzzz__qingjian"] = "每轮限一次，当你于摸牌阶段外获得牌后，你可以展示任意张牌并将这些牌交给一名其他角色，然后当前回合角色本回合手牌上限+X"..
  "（X为你以此法展示的牌的类型数）。",

  ["#wzzz__qingjian-invoke"] = "清俭：你可以将任意张牌交给一名其他角色，并令 %dest 手牌上限增加",

  ["$wzzz__qingjian1"] = "清，乃为人之本。俭，乃做人之道！",
  ["$wzzz__qingjian2"] = "国家未定，岂可安于享受？",
}

qingjian:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(qingjian.name) and player:usedSkillTimes(qingjian.name, Player.HistoryRound) == 0 and
      not player:isNude() and player.phase ~= Player.Draw and #player.room:getOtherPlayers(player, false) > 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand then
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = #player:getCardIds("he"),
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__qingjian-invoke::"..room.current.id,
      skill_name = qingjian.name,
      cancelable = true,
      no_indicate = true,
    })
    if #to > 0 and #cards > 0 then
      event:setCostData(self, { tos = to, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    local types = {}
    for _, id in ipairs(cards) do
      table.insertIfNeed(types, Fk:getCardById(id).type)
    end
    room:moveCardTo(cards, Player.Hand, event:getCostData(self).tos[1], fk.ReasonGive, qingjian.name, nil, true, player)
    if not room.current.dead then
      room:addPlayerMark(room.current, MarkEnum.AddMaxCardsInTurn, #types)
    end
  end,
})

return qingjian
