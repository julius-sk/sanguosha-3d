-- General: 界周泰 (tj204__jiezhoutai) / Skill: 不屈 (tj204__buqu)
-- adapted from ol/pkg/ol_shzl/skills/buqu.lua (FreeKill community package, GPL-3.0)；
-- 出现相同点数后重铸任意张牌、四种花色令上次伤害来源失去体力是图鉴版新增
local buqu = fk.CreateSkill{
  name = "tj204__buqu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj204__buqu"] = "不屈",
  [":tj204__buqu"] = "锁定技，当你处于濒死状态时，你将牌堆顶的一张牌置于你的武将牌上，称为“创”，若此牌的点数与已有的“创”点数均不同，则你将体力回复至1点，若出现相同点数则将此牌置入弃牌堆并重铸任意张牌，且你重铸的牌包括四种不同花色时令上次对你造成伤害的角色失去一点体力。若你的武将牌上有“创”，则你的手牌上限与“创”的数量相等。",

  ["tj204__buqu_scar"] = "创",
  ["#tj204__buqu-recast"] = "不屈：你可以重铸任意张牌（包括四种花色则令上次对你造成伤害的角色失去1点体力）",
}

buqu:addEffect(fk.AskForPeaches, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(buqu.name) and player.dying
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:getNCards(1)[1]
    if not card then return end
    player:addToPile("tj204__buqu_scar", card, true, buqu.name)
    if player.dead or not table.contains(player:getPile("tj204__buqu_scar"), card) then return false end
    local success = true
    for _, id in ipairs(player:getPile("tj204__buqu_scar")) do
      if id ~= card and Fk:getCardById(id).number == Fk:getCardById(card).number then
        success = false
        break
      end
    end
    if success then
      if player.hp < 1 then
        room:recover{
          who = player,
          num = 1 - player.hp,
          recoverBy = player,
          skillName = buqu.name,
        }
      end
    else
      room:moveCardTo(card, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, buqu.name, nil, true, player)
      if player.dead or player:isNude() then return end
      local cards = room:askToCards(player, {
        min_num = 1,
        max_num = 999,
        include_equip = true,
        skill_name = buqu.name,
        prompt = "#tj204__buqu-recast",
        cancelable = true,
      })
      if #cards == 0 then return end
      local suits = {}
      for _, id in ipairs(cards) do
        local suit = Fk:getCardById(id).suit
        if suit ~= Card.NoSuit then table.insertIfNeed(suits, suit) end
      end
      room:recastCard(cards, player, buqu.name)
      if #suits == 4 and player:getMark("tj204__buqu_last") ~= 0 then
        local from = room:getPlayerById(player:getMark("tj204__buqu_last"))
        if from and not from.dead then
          room:doIndicate(player, { from })
          room:loseHp(from, 1, buqu.name)
        end
      end
    end
  end,
})

-- 记录上次对你造成伤害的角色
buqu:addEffect(fk.Damaged, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(buqu.name, true) and data.from ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj204__buqu_last", data.from.id)
  end,
})

buqu:addEffect("maxcards", {
  fixed_func = function (self, player)
    if player:hasSkill(buqu.name) and #player:getPile("tj204__buqu_scar") > 0 then
      return #player:getPile("tj204__buqu_scar")
    end
  end,
})

-- 濒死时重铸：除【桃】【酒】外的手牌全部重铸（找救命牌，顺便凑四花色）
buqu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local hand = ai.player:getCardIds("h")
    return table.filter(ai:getEnabledCards(), function(id)
      local name = Fk:getCardById(id).trueName
      return table.contains(hand, id) and name ~= "peach" and name ~= "analeptic"
    end), 1
  end,
})

return buqu
