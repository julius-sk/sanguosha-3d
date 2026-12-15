-- General: 许靖 (tj150__xujing)
-- Skill: 赏誉 (tj150__shangyu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/shangyu.lua (GPL-3.0)
local tj150__shangyu = fk.CreateSkill {
  name = "tj150__shangyu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj150__shangyu"] = "赏誉",
  [":tj150__shangyu"] = "锁定技，游戏开始时，你获得一张【杀】并标记之，然后将之交给一名角色：1.当一名角色使用此【杀】造成伤害后，你与其各摸一张牌；2.当此【杀】进入弃牌堆后，你将之交给一名本回合未以此法获得过此【杀】的角色。",

  ["#tj150__shangyu-give"] = "赏誉：将“赏誉”牌%arg交给一名角色",
  ["@@tj150__shangyu-inhand"] = "赏誉",
}

tj150__shangyu:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj150__shangyu.name)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = room:getCardsFromPileByRule("slash", 1)
    if #cards > 0 then
      local id = cards[1]
      room:setPlayerMark(player, "tj150__shangyu_slash", id)
      local card = Fk:getCardById(id)
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, tj150__shangyu.name, nil, true, player)
      if player.dead or not table.contains(player:getCardIds("h"), id) then return end
      -- mandatory: hand it to a character (choosing yourself keeps it)
      local to = room:askToChoosePlayers(player, {
        targets = room.alive_players,
        min_num = 1,
        max_num = 1,
        prompt = "#tj150__shangyu-give:::" .. card:toLogString(),
        skill_name = tj150__shangyu.name,
        cancelable = false,
      })
      if #to > 0 and to[1] ~= player then
        room:moveCardTo(card, Card.PlayerHand, to[1], fk.ReasonGive, tj150__shangyu.name, nil, true, player)
      end
    end
  end,
})

tj150__shangyu:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(tj150__shangyu.name) and player:getMark("tj150__shangyu_slash") ~= 0 and
      table.find(player.room.alive_players, function (p)
        return not table.contains(player:getTableMark("tj150__shangyu-turn"), p.id)
      end) then
      local id = player:getMark("tj150__shangyu_slash")
      if not table.contains(player.room.discard_pile, id) then return false end
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if info.cardId == id then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return not table.contains(player:getTableMark("tj150__shangyu-turn"), p.id)
    end)
    local card = Fk:getCardById(player:getMark("tj150__shangyu_slash"))
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj150__shangyu-give:::" .. card:toLogString(),
      skill_name = tj150__shangyu.name,
      cancelable = false,
    })[1]
    room:addTableMark(player, "tj150__shangyu-turn", to.id)
    room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonGive, tj150__shangyu.name, nil, true, player)
  end,

  can_refresh = function (self, event, target, player, data)
    return not player.dead and player:getMark("tj150__shangyu_slash") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local id = player:getMark("tj150__shangyu_slash")
    if room:getCardArea(id) == Card.PlayerHand then
      room:setCardMark(Fk:getCardById(id), "@@tj150__shangyu-inhand", 1)
    end
  end,
})

tj150__shangyu:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(tj150__shangyu.name) and player:getMark("tj150__shangyu_slash") ~= 0 and target and
      data.card and data.card.trueName == "slash" and
      #Card:getIdList(data.card) == 1 and Card:getIdList(data.card)[1] == player:getMark("tj150__shangyu_slash") then
        local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
        if use_event then
          local use = use_event.data
          if not use.from.dead then
            event:setCostData(self, {tos = {use.from}})
            return true
          end
        end
      end
  end,
  on_use = function (self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player:drawCards(1, tj150__shangyu.name)
    if not to.dead then
      to:drawCards(1, tj150__shangyu.name)
    end
  end,
})

-- AI：“赏誉”【杀】交给手牌最少的其他队友（其用它造成伤害双方各摸一张），没有就留给自己/随便一名非敌人。
tj150__shangyu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets, best = ai:getEnabledTargets(), nil
    for _, p in ipairs(targets) do
      if p ~= ai.player and ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    best = best or (table.contains(targets, ai.player) and ai.player) or
      table.find(targets, function(p) return not ai:isEnemy(p) end) or targets[1]
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj150__shangyu
