-- General: 曹芳 (tj071__caofang)
-- Skill: 置民 (tj071__zhimin)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhimin.lua

local zhimin = fk.CreateSkill{
  name = "tj071__zhimin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj071__zhimin"] = "置民",
  [":tj071__zhimin"] = "锁定技，每轮开始时，你选择至多X名其他角色，你获得这些角色点数最小的一张手牌（X为你的体力值）。你回合外获得的手牌标记为“民”，你失去“民”牌后将手牌摸至体力上限。",

  ["@@tj071__zhimin-inhand"] = "民",
  ["#tj071__zhimin-choose"] = "置民：选择至多%arg名其他角色，获得这些角色手牌中点数最小的一张牌",
}

zhimin:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhimin.name) and player.hp > 0 and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isKongcheng()
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isKongcheng()
    end)
    targets = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = player.hp,
      prompt = "#tj071__zhimin-choose:::"..player.hp,
      skill_name = zhimin.name,
      cancelable = false,
    })
    room:sortByAction(targets)
    local cards = {}
    for _, to in ipairs(targets) do
      local hand = to:getCardIds("h")
      local ids = table.filter(hand, function(id)
        return table.every(hand, function(id2)
          return Fk:getCardById(id).number <= Fk:getCardById(id2).number
        end)
      end)
      if #ids > 0 then
        table.insert(cards, room:tableRandomPick(ids, 1)[1])
      end
    end
    if #cards > 0 then
      room:moveCardTo(cards, Player.Hand, player, fk.ReasonPrey, zhimin.name, nil, false, player)
    end
  end,
})

zhimin:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhimin.name) then
      local cards1, cards2 = {}, {}
      local mark = player:getTableMark("tj071__zhimin_record")
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand and player.room.current ~= player then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              table.insert(cards1, info.cardId)
            end
          end
        elseif move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Player.Hand and table.contains(mark, info.cardId) then
              table.insert(cards2, info.cardId)
            end
          end
        end
      end
      if #cards1 > 0 or #cards2 > 0 then
        event:setCostData(self, { extra_data = { cards1, cards2 } })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = table.simpleClone(event:getCostData(self).extra_data)
    local mark = player:getTableMark("tj071__zhimin_record")
    if #dat[1] > 0 then
      table.insertTableIfNeed(mark, dat[1])
      for _, id in ipairs(dat[1]) do
        room:setCardMark(Fk:getCardById(id), "@@tj071__zhimin-inhand", 1)
      end
    end
    for _, id in ipairs(dat[2]) do
      table.removeOne(mark, id)
    end
    room:setPlayerMark(player, "tj071__zhimin_record", mark)
    if #dat[2] > 0 then
      local num = player.maxHp - player:getHandcardNum()
      if num > 0 then
        player:drawCards(num, zhimin.name)
      end
    end
  end,
})

-- AI（必须选至少一人）：选敌人，手牌多的优先；名额有剩不拿队友的。没有敌人可选时拿手牌最多的队友一张。
zhimin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local max = ai.data[4].num or 1
    local enemies, friends = {}, {}
    for _, p in ipairs(ai:getEnabledTargets()) do
      table.insert(ai:isEnemy(p) and enemies or friends, p)
    end
    local byHand = function(a, b) return a:getHandcardNum() > b:getHandcardNum() end
    if #enemies > 0 then
      table.sort(enemies, byHand)
      return table.slice(enemies, 1, math.min(max, #enemies) + 1), 1
    end
    table.sort(friends, byHand)
    return { friends[1] }, 1
  end,
})

zhimin:addLoseEffect(function(self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "tj071__zhimin_record", 0)
  for _, id in ipairs(player:getCardIds("h")) do
    room:setCardMark(Fk:getCardById(id), "@@tj071__zhimin-inhand", 0)
  end
end)

return zhimin
