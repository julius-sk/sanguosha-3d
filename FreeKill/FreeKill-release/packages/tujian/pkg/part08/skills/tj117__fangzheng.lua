-- General: 蒋琬 (tj117__jiangwan)
-- Skill: 方整 (tj117__fangzheng)
-- adapted from tenyear/pkg/tenyear_test/skills/fangzheng.lua

local fangzheng = fk.CreateSkill{
  name = "tj117__fangzheng",
}

Fk:loadTranslationTable{
  ["tj117__fangzheng"] = "方整",
  [":tj117__fangzheng"] = "①准备阶段，若你手牌中的花色数为偶数，你可观看牌堆顶4张牌，然后以任意顺序将这些牌置于牌堆顶或牌堆底； ②出牌阶段每个数字限一次，你使用一张牌时，若你使用此牌前手牌数为偶数，你可令至多两名角色各摸两张牌，且因此摸的牌本回合不计手牌上限。",

  ["#tj117__fangzheng-choose"] = "方整：你可以令至多两名角色各摸两张牌",
  ["@@tj117__fangzheng-inhand-turn"] = "不计上限",
}

fangzheng:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(fangzheng.name) and player.phase == Player.Start then
      local suits = {}
      for _, id in ipairs(player:getCardIds("h")) do
        table.insertIfNeed(suits, Fk:getCardById(id).suit)
      end
      table.removeOne(suits, Card.NoSuit)
      return #suits % 2 == 0
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:askToGuanxing(player, { cards = room:getNCards(4), skill_name = fangzheng.name })
  end,
})

-- record the hand count right before the card leaves the hand
fangzheng:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(fangzheng.name, true) and player.phase == Player.Play and
      player:getHandcardNum() % 2 == 0 and
      not table.contains(player:getTableMark("tj117__fangzheng-phase"), player:getHandcardNum())
  end,
  on_refresh = function (self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj117__fangzheng = player:getHandcardNum()
  end,
})

fangzheng:addEffect(fk.CardUsing, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(fangzheng.name) and
      player.phase == Player.Play and
      data.extra_data and data.extra_data.tj117__fangzheng and
      not table.contains(player:getTableMark("tj117__fangzheng-phase"), data.extra_data.tj117__fangzheng)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 2,
      targets = room.alive_players,
      skill_name = fangzheng.name,
      prompt = "#tj117__fangzheng-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, "tj117__fangzheng-phase", data.extra_data.tj117__fangzheng)
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead then
        p:drawCards(2, fangzheng.name, nil, "@@tj117__fangzheng-inhand-turn")
      end
    end
  end,
})

fangzheng:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    return card:getMark("@@tj117__fangzheng-inhand-turn") > 0
  end,
})

-- ①观看牌堆顶：无代价，总是发动
fangzheng:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- ②令至多两名友方（含自己）各摸两张
fangzheng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      cancelable = true, max_num = 2,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:drawCards(p, 2, self.skill_name)
      end,
    }
  end,
})

return fangzheng
