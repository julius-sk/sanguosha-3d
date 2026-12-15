-- General: 乐邹氏 (tj288__lezoushi) / Skill: 韵筝 (tj288__yunzheng)
-- adapted from tenyear/pkg/tenyear_huicui/skills/yunzheng.lua (FreeKill community package, GPL-3.0)
local tj288__yunzheng = fk.CreateSkill {
  name = "tj288__yunzheng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj288__yunzheng"] = "韵筝",
  [":tj288__yunzheng"] = "锁定技，游戏开始时，将初始手牌标记为“筝”牌（“筝”牌不计入你的手牌上限）；手牌中有“筝”牌的其他角色的所有非锁定技失效。",

  ["@@tj288__yunzheng-inhand"] = "筝",
  ["@tj288__yunzheng"] = "筝",

}

tj288__yunzheng:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj288__yunzheng.name) and not player:isKongcheng()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = player:getCardIds("h")
    local card
    for _, id in ipairs(cards) do
      card = Fk:getCardById(id)
      room:setCardMark(card, "@@tj288__yunzheng-inhand", 1)
      room:setCardMark(card, tj288__yunzheng.name, 1)
    end
    room:setPlayerMark(player, "@tj288__yunzheng", #cards)
  end,
})

tj288__yunzheng:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            return true
          end
        end
      end
      if move.to == player and move.toArea == Player.Hand and #move.moveInfo > 0 then
        return true
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local card
    local x = #table.filter(player:getCardIds("h"), function (id)
      card = Fk:getCardById(id)
      if card:getMark(tj288__yunzheng.name) > 0 then
        if card:getMark("@@tj288__yunzheng-inhand") == 0 then
          room:setCardMark(card, "@@tj288__yunzheng-inhand", 1)
        end
        return true
      end
    end)
    if player:getMark("@tj288__yunzheng") ~= x then
      room:setPlayerMark(player, "@tj288__yunzheng", x)
    end
  end,
})

tj288__yunzheng:addLoseEffect(function (self, player, is_death)
  local room = player.room
  if table.every(room.alive_players, function (p)
    return not p:hasSkill(tj288__yunzheng.name, true)
  end) then
    for _, p in ipairs(room.alive_players) do
      for _, id in ipairs(p:getCardIds("h")) do
        room:setCardMark(Fk:getCardById(id), "@@tj288__yunzheng-inhand", 0)
      end
      room:setPlayerMark(p, "@tj288__yunzheng", 0)
    end
  end
end)

tj288__yunzheng:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return player:hasSkill(tj288__yunzheng.name) and card:getMark("tj288__yunzheng") > 0
  end,
})

tj288__yunzheng:addEffect("invalidity", {
  invalidity_func = function(self, from, skill)
    if from:getMark("@tj288__yunzheng") > 0 and skill:isPlayerSkill(from) and
      table.contains(from:getSkillNameList(), skill:getSkeleton().name) and not skill:hasTag(Skill.Compulsory) then
      return table.find(Fk:currentRoom().alive_players, function(p)
        return p ~= from and p:hasSkill(tj288__yunzheng.name)
      end)
    end
  end,
})

return tj288__yunzheng
