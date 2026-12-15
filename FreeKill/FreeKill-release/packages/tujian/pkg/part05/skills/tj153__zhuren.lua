-- 谋蒲元 (tj153__moupuyuan) / 铸刃 (tj153__zhuren)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhuren.lua (FreeKill community package, GPL-3.0)

local tj153__zhuren = fk.CreateSkill {
  name = "tj153__zhuren",
}

Fk:loadTranslationTable{
  ["tj153__zhuren"] = "铸刃",
  [":tj153__zhuren"] = "出牌阶段限两次，你可以重铸一张牌并进行判定，若结果点数不大于你弃置牌的点数，你获得一张与你弃置牌花色相同的“铸刃”装备，若此牌已加入游戏或结果点数大于你弃置牌的点数，你获得一张【杀】（【天雷刃】须重铸【闪电】获得且跳过判定）。",

  ["#tj153__zhuren"] = "铸刃：重铸一张牌并判定，根据此牌花色点数打造专属武器！",

}

local WEAPONS = {
  { "red_spear", Card.Heart, 1 },
  { "quenched_blade", Card.Diamond, 1 },
  { "poisonous_dagger", Card.Spade, 1 },
  { "water_sword", Card.Club, 1 },
  { "thunder_blade", Card.Spade, 1 },
}

tj153__zhuren:addEffect("active", {
  anim_type = "special",
  prompt = "#tj153__zhuren",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj153__zhuren.name, Player.HistoryPhase) < 2
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local card = Fk:getCardById(effect.cards[1])
    local number, suit, is_lightning = card.number, card.suit, card.trueName == "lightning"
    room:recastCard(effect.cards, player, tj153__zhuren.name)
    if player.dead then return end
    local name = "slash"
    if is_lightning then
      -- thunder_blade: recast a lightning, no judgement
      name = "thunder_blade"
    else
      local judge = {
        who = player,
        reason = tj153__zhuren.name,
        pattern = ".",
      }
      room:judge(judge)
      if player.dead then return end
      if judge.card and judge.card.number <= number then
        if suit == Card.Heart then
          name = "red_spear"
        elseif suit == Card.Diamond then
          name = "quenched_blade"
        elseif suit == Card.Spade then
          name = "poisonous_dagger"
        elseif suit == Card.Club then
          name = "water_sword"
        end
      end
    end
    local get
    if name ~= "slash" then
      -- the weapons are derived cards of the tenyear package; each exists once
      local specs = table.filter(WEAPONS, function(v)
        return Fk.all_card_types[v[1]] ~= nil
      end)
      if #specs > 0 then
        get = table.find(room:prepareDeriveCards(specs, "tj153__zhuren_derivecards"), function(id)
          return room:getCardArea(id) == Card.Void and Fk:getCardById(id).name == name
        end)
      end
      if not get then
        name = "slash"
      end
    end
    if name == "slash" then
      local ids = room:getCardsFromPileByRule("slash")
      if #ids > 0 then
        room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, tj153__zhuren.name, nil, true, player)
      end
    elseif get then
      room:setCardMark(Fk:getCardById(get), MarkEnum.DestructIntoDiscard, 1)
      room:moveCardTo(get, Card.PlayerHand, player, fk.ReasonJustMove, tj153__zhuren.name, nil, true, player)
    end
  end,
})

-- AI：重铸不亏牌，还能白拿一张【杀】或武器，所以出牌阶段尽早用满两次。
--     重铸的牌：有【闪电】先用它（直接得【天雷刃】）；否则挑点数大（判定易成）且不值钱的手牌。
tj153__zhuren:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    local best, best_v = nil, -100
    for _, id in ipairs(ai.player:getCardIds("h")) do
      local c = Fk:getCardById(id)
      local v = c.trueName == "lightning" and 100 or (c.number / 3 - ai:getCardValue(id, "keep_value"))
      if v > best_v then best, best_v = id, v end
    end
    if not best then return nil end
    return { { best }, {} }, 60
  end,
})

return tj153__zhuren
