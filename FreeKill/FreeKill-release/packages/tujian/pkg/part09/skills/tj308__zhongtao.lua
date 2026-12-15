-- General: 威马超 (tj308__weimachao) / Skill: 众讨
-- adapted from tenyear/pkg/tenyear_wei/skills/zhongtao.lua
local zhongtao = fk.CreateSkill {
  name = "tj308__zhongtao",
}

Fk:loadTranslationTable{
  ["tj308__zhongtao"] = "众讨",
  [":tj308__zhongtao"] = "出牌阶段限一次，你可以选择X+1种花色（X为你已损失的体力值），然后随机从场上、弃牌堆或牌堆获得你选择花色的各一张牌。若如此做，你使用三种类别的牌后，此技能视为未发动过。",

  ["#tj308__zhongtao"] = "众讨：请选择%arg种花色",

}

zhongtao:addEffect("active", {
  anim_type = "drawcard",
  prompt = function(self, player)
    return "#tj308__zhongtao:::" .. math.min(4, 1 + player:getLostHp())
  end,
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    return UI.CheckBox {
      choices = { "heart", "diamond", "spade", "club" },
      min_num = math.min(4, 1 + player:getLostHp()),
      max_num = math.min(4, 1 + player:getLostHp()),
    }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  feasible = function(self, player, selected, selected_cards, card)
    return type(self.interaction.data) == "table" and #self.interaction.data > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local choices = self.interaction.data

    local cardsOnField = {}
    local suitsOnField = {}
    for _, p in ipairs(room.alive_players) do
      local cards = p:getCardIds("ej")
      for _, id in ipairs(cards) do
        local suit = Fk:getCardById(id):getSuitString()
        if table.contains(choices, suit) then
          cardsOnField[suit] = cardsOnField[suit] or {}
          table.insert(cardsOnField[suit], id)
          table.insertIfNeed(suitsOnField, suit)
        end
      end
    end

    local moves = {}

    if next(cardsOnField) then
      local randomSuit = room:tableRandomPick(suitsOnField)
      table.removeOne(choices, randomSuit)
      local ids = room:tableRandomPick(cardsOnField[randomSuit], 1)
      table.removeOne(cardsOnField[randomSuit], ids[1])
      table.insert(moves, {
        ids = ids,
        from = room:getCardOwner(ids[1]),
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonPrey,
        skillName = zhongtao.name,
        proposer = player,
        moveVisible = true,
      })
    end

    for _, suit in ipairs(choices) do
      local ids = room:getCardsFromPileByRule(".|.|" .. suit, 1, "discardPile")
      if #ids > 0 then
        table.insert(moves, {
          ids = ids,
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonPrey,
          skillName = zhongtao.name,
          proposer = player,
          moveVisible = true,
        })
      else
        ids = room:getCardsFromPileByRule(".|.|" .. suit)
        if #ids > 0 then
          table.insert(moves, {
            ids = ids,
            to = player,
            toArea = Card.PlayerHand,
            moveReason = fk.ReasonPrey,
            skillName = zhongtao.name,
            proposer = player,
            moveVisible = false,
          })
        else
          -- 牌堆与弃牌堆均无此花色：从场上随机获得该花色的一张牌（来源为该牌的实际拥有者）
          ids = room:tableRandomPick(cardsOnField[suit] or {}, 1)
          if #ids > 0 then
            table.insert(moves, {
              ids = ids,
              from = room:getCardOwner(ids[1]),
              to = player,
              toArea = Card.PlayerHand,
              moveReason = fk.ReasonPrey,
              skillName = zhongtao.name,
              proposer = player,
              moveVisible = true,
            })
          end
        end
      end
    end

    if next(moves) then
      room:moveCards(table.unpack(moves))
    end
  end,
})

zhongtao:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(zhongtao.name, true) and
      player.phase == Player.Play and
      not table.contains(player:getTableMark("tj308__zhongtao_record-phase"), data.card.type)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, "tj308__zhongtao_record-phase", data.card.type)

    if #player:getMark("tj308__zhongtao_record-phase") > 2 then
      room:setPlayerMark(player, "tj308__zhongtao_record-phase", 0)
      if player:usedSkillTimes(zhongtao.name) > 0 then
        player:clearSkillHistory(zhongtao.name)
      end
    end
  end,
})

-- AI: free cards. One chosen suit may be taken from the field, so favour suits sitting in enemies' areas
-- (or a delayed trick on friends) and avoid suits only friends wear; then suits I lack in hand.
zhongtao:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local me = ai.player
    local n = math.min(4, 1 + me:getLostHp())
    local score = {}
    for _, suit in ipairs({ "heart", "diamond", "spade", "club" }) do
      local s = 0
      for _, p in ipairs(ai.room.alive_players) do
        for _, id in ipairs(p:getCardIds("e")) do
          if Fk:getCardById(id):getSuitString() == suit then s = s + (ai:isEnemy(p) and 1 or -2) end
        end
        for _, id in ipairs(p:getCardIds("j")) do
          if Fk:getCardById(id):getSuitString() == suit then s = s + (ai:isFriend(p) and 2 or -1) end
        end
      end
      for _, id in ipairs(me:getCardIds("h")) do
        if Fk:getCardById(id):getSuitString() == suit then s = s - 0.5 end
      end
      table.insert(score, { suit, s })
    end
    table.sort(score, function(a, b) return a[2] > b[2] end)
    local suits = {}
    for i = 1, n do table.insert(suits, score[i][1]) end
    return { {}, {}, suits }, 20 * n
  end,
})

return zhongtao
