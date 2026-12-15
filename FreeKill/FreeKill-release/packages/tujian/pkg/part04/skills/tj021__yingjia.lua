-- General: 谋曹洪 (tj021__moucaohong)
-- Skill: 迎驾 (tj021__yingjia)
-- adapted from tenyear/pkg/tenyear_mou/skills/yingjia.lua; shovel part after ol/pkg/ol_other/skills/mojin.lua

local yingjia = fk.CreateSkill{
  name = "tj021__yingjia",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj021__yingjia"] = "迎驾",
  [":tj021__yingjia"] = "锁定技，①当你对其他角色使用牌后，本回合你计算与其的距离视为1，然后若你与所有其他角色的距离均为1，每名角色每回合限一次，你可以获得一名其他角色所有手牌，然后交给其等量的牌。②你的回合开始时，你将【洛阳铲】置于你的武器栏中。当你失去装备区里的【洛阳铲】后，你令此牌销毁。",

  ["#tj021__yingjia-choose"] = "迎驾：你可以获得一名其他角色的所有手牌，然后交给其等量的牌",
  ["#tj021__yingjia-give"] = "迎驾：请交给 %dest %arg张牌",
}

yingjia:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yingjia.name) and
      table.find(data.tos, function(p)
        return p ~= player
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(data.tos) do
      if p ~= player and not p.dead then
        room:addTableMarkIfNeed(player, "tj021__yingjia-turn", p.id)
      end
    end
    if not table.every(room:getOtherPlayers(player, false), function(p)
      return player:distanceTo(p) == 1
    end) then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isKongcheng() and not table.contains(player:getTableMark("tj021__yingjia_prey-turn"), p.id)
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = yingjia.name,
      prompt = "#tj021__yingjia-choose",
      cancelable = true,
    })
    if #tos == 0 then return end
    local to = tos[1]
    room:addTableMarkIfNeed(player, "tj021__yingjia_prey-turn", to.id)
    local n = to:getHandcardNum()
    room:moveCardTo(to:getCardIds("h"), Card.PlayerHand, player, fk.ReasonPrey, yingjia.name, nil, false, player)
    if player.dead or to.dead or player:isNude() then return end
    local cards = player:getCardIds("he")
    if #cards > n then
      cards = room:askToCards(player, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = yingjia.name,
        prompt = "#tj021__yingjia-give::"..to.id..":"..n,
        cancelable = false,
      })
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, yingjia.name, nil, false, player)
    end
  end,
})

yingjia:addEffect("distance", {
  fixed_func = function(self, from, to)
    if table.contains(from:getTableMark("tj021__yingjia-turn"), to.id) then
      return 1
    end
  end,
})

---@param room Room
---@return integer?
local function getShovel(room)
  -- 【洛阳铲】 is a derived card of the ol package; without it this part does nothing
  if not Fk.all_card_types["luoyang_shovel"] then return nil end
  return table.find(room:prepareDeriveCards({ { "luoyang_shovel", Card.Spade, 13 } }, yingjia.name), function(id)
    return room:getCardArea(id) == Card.Void
  end)
end

yingjia:addEffect(fk.TurnStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(yingjia.name) then
      local card = getShovel(player.room)
      return card and player:canMoveCardIntoEquip(card, true)
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = getShovel(room)
    if card then
      -- destroyed when it leaves the owner's equip area
      room:setCardMark(Fk:getCardById(card), MarkEnum.DestructOutMyEquip, 1)
      room:moveCardIntoEquip(player, card, yingjia.name, true, player)
    end
  end,
})

yingjia:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "tj021__yingjia_prey-turn", 0)
end)

-- AI：换牌只找敌人（手牌最多的），交还时给最不值钱的牌
yingjia:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, 1
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and p:getHandcardNum() >= n then best, n = p, p:getHandcardNum() end
    end
    return best and { best } or {}, 1
  end,
})
yingjia:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, ai.data[4].num + 1), 0
  end,
})

return yingjia
