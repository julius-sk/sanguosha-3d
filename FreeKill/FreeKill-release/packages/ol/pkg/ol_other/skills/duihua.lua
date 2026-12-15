
local duihua = fk.CreateSkill{
  name = "duihua",
}

Fk:loadTranslationTable{
  ["duihua"] = "对话",
  [":duihua"] = "出牌阶段限两次，你可以消耗20K Token并展示一张牌，生成与此牌最直接、最相关、最不绕弯子、且胜率最高的一组牌。"..
  "你可以获得这些牌，或额外消耗10K Token并弃置展示牌，重新生成一组牌。",

  ["#duihua"] = "对话：消耗20K Token展示一张牌，小杀将为你推荐最直接、最相关、最不绕弯子、且胜率最高的一组牌",
  ["#duihua-choice"] = "好的呀，我推荐以下牌。<br>%arg",
  ["duihua_chat1"] = "三国杀第一直球，就是最优解，别想太多。",
  ["duihua_chat2"] = "把零散的杀聚成一点突破，这是“聚沙成塔”的抽象暴力美学。",
  ["duihua_chat3"] = "杀他的人不是你自己，而是远快于血条归零的心理崩盘。",
  ["duihua_chat4"] = "两害相权取其轻，两利相权取其锐——把命运玩成阴人的工具。",
  ["duihua_chat5"] = "稳扎稳打，细水长流、自给自足最重要。",
  ["duihua_retry"] = "重新生成（消耗10K Token）",
  ["duihua_prey"] = "获取卡牌",

  ["$duihua1"] = "这组牌的优势在于思路清晰、目标明确、不绕弯子。",
  ["$duihua2"] = "请稍等，正在思考……",
  ["$duihua3"] = "感谢反馈，您的选择将被用于改进我的推荐模型。",
  ["$duihua4"] = "不好意思，我重新审视了一遍，似乎还有优化空间。建议重新生成一次。",
}

local function sortCards(player)
  local room = player.room
  local all_cards = table.connect(room.draw_pile, room.discard_pile)
  for _, p in ipairs(room.alive_players) do
    table.insertTable(all_cards, p:getCardIds("hej"))
  end
  local cards = table.filter(all_cards, function (id)
    return player:canUseOrResponseInCurrent(Fk:getCardById(id))
  end)
  player.ai:sortCards(cards, "use_priority", true)
  return cards
end

duihua:addEffect("active", {
  anim_type = "drawcard",
  audio_index = { 1, 2 },
  card_num = 1,
  target_num = 0,
  prompt = "#duihua",
  can_use = function(self, player)
    return player:usedSkillTimes(duihua.name, Player.HistoryPhase) < 2 and
      player:getMark("@funeng") >= 20
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:removePlayerMark(player, "@funeng", 20)
    local card = Fk:getCardById(effect.cards[1])
    player:showCards(effect.cards)
    if player.dead then return end
    local all_ids = sortCards(player)
    local ids = room:tableRandomPick(table.slice(all_ids, 1, 20), 3)
    local choices = { "duihua_prey" }
    if player:getMark("@funeng") >= 10 then
      table.insert(choices, 1, "duihua_retry")
    end
    local choice = room:askToViewCardsAndChoice(player, {
      cards = ids,
      choices = choices,
      skill_name = duihua.name,
      prompt = "#duihua-choice:::duihua_chat"..math.random(5),
    })
    if choice == "duihua_prey" then
      player:broadcastSkillInvoke(duihua.name, 3)
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonPrey, duihua.name, nil, true, player)
      return
    else
      player:broadcastSkillInvoke(duihua.name, 4)
      room:removePlayerMark(player, "@funeng", 10)
      if table.contains(player:getCardIds("h"), effect.cards[1]) and
        not player:prohibitDiscard(effect.cards[1]) then
        room:throwCard(effect.cards, duihua.name, player, player)
        if player.dead then return end
      end
      for _, id in ipairs(ids) do
        table.removeOne(all_ids, id)
      end
      if #all_ids < 3 then
        for _, id in ipairs(ids) do
          table.insert(all_ids, id)
          if #all_ids == 3 then
            break
          end
        end
      end
      ids = room:tableRandomPick(table.slice(all_ids, 1, 20), 3)
      choice = room:askToViewCardsAndChoice(player, {
        cards = ids,
        choices = { "duihua_prey" },
        skill_name = duihua.name,
        prompt = "#duihua-choice:::duihua_chat"..math.random(5),
      })
      player:broadcastSkillInvoke(duihua.name, 3)
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonPrey, duihua.name, nil, true, player)
    end
  end,
})

return duihua
