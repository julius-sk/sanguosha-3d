local dunji = fk.CreateSkill{
  name = "dunji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["dunji"] = "遁迹",
  [":dunji"] = "锁定技，当你每回合首次使用黑色牌后，你令一名角色用一张手牌交换此牌。",

  ["#dunji-choose"] = "遁迹：令一名角色用一张手牌交换此%arg",
  ["#dunji-ask"] = "遁迹：请用一张手牌交换此%arg",
  ["@[chara]dunji"] = "遁迹",

  ["$dunji1"] = "收敛身形，隐迹鲁阳。",
  ["$dunji2"] = "家严手迹，望君台鉴。",
}

--当你每回合首次使用黑色牌后，你令一名角色获得1枚“遁迹”，其将一张手牌置入弃牌堆，若如此做，其从处理区里获得你使用的牌对应的所有实体牌。
dunji:addEffect(fk.CardUseFinished, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(dunji.name) and data.card.color == Card.Black and
      player:usedSkillTimes(dunji.name, Player.HistoryTurn) == 0 then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        return e.data.from == player and e.data.card.color == Card.Black
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.dead then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = dunji.name,
      prompt = "#dunji-choose:::"..data.card:toLogString(),
      cancelable = false,
    })[1]
    room:setPlayerMark(player, "@[chara]dunji", to.id)
    local card = room:askToCards(to, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = dunji.name,
      prompt = "#dunji-ask:::"..data.card:toLogString(),
      cancelable = false,
    })
    if #card == 0 then return end
    room:moveCardTo(card, Card.DiscardPile, nil, fk.ReasonJustMove, dunji.name)
    if not to.dead and room:getCardArea(data.card) == Card.Processing then
      room:obtainCard(to, data.card, true, fk.ReasonJustMove, player, dunji.name)
    end
  end,
})

return dunji
