-- General: 界姜维 (tj109__jiejiangwei)
-- Skill: 麒麟 (tj109__qilin)
-- adapted from tenyear/pkg/tenyear_sp/skills/jiufa.lua (GPL-3.0) -- the "reveal nine cards" part
local qilin = fk.CreateSkill {
  name = "tj109__qilin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj109__qilin"] = "麒麟",
  [":tj109__qilin"] = "锁定技，你每失去一点体力增加一点体力上限，然后你摸两张牌并弃一张牌。当你受到伤害时，你改为失去等量体力并增加一点手牌上限。当你脱离濒死时，你可以亮出牌堆顶的九张牌，你选择并获得其中点数重复的牌各一张，其余的牌置入弃牌堆。",

  ["#tj109__qilin-invoke"] = "麒麟：是否亮出牌堆顶九张牌，获得其中点数重复的牌各一张？",
  ["#tj109__qilin"] = "麒麟：从亮出的牌中获得每个重复点数的牌各一张",
  ["#tj109__qilin-discard"] = "麒麟：请弃置一张牌",
}

Fk:addPoxiMethod{
  name = "tj109__qilin",
  prompt = "#tj109__qilin",
  card_filter = function(to_select, selected, data, extra_data)
    return table.contains(extra_data.get, to_select) and
      not table.find(selected, function (id)
        return Fk:getCardById(id).number == Fk:getCardById(to_select).number
      end)
  end,
  feasible = function (selected, data, extra_data)
    return #selected > 0
  end,
}

-- each point of hp lost: +1 max hp, draw two, discard one
qilin:addEffect(fk.HpLost, {
  anim_type = "drawcard",
  trigger_times = function(self, event, target, player, data)
    return data.num
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qilin.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    player:drawCards(2, qilin.name)
    if player.dead or player:isNude() then return end
    room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = qilin.name,
      prompt = "#tj109__qilin-discard",
      cancelable = false,
    })
  end,
})

-- damage is converted into hp loss, +1 hand limit
qilin:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qilin.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = data.damage
    data:preventDamage()
    room:addPlayerMark(player, MarkEnum.AddMaxCards, 1)
    room:loseHp(player, n, qilin.name)
  end,
})

qilin:addEffect(fk.AfterDying, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qilin.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = qilin.name,
      prompt = "#tj109__qilin-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:getNCards(9)
    room:turnOverCardsFromDrawPile(player, cards, qilin.name)
    local get = table.filter(cards, function (id)
      return table.find(cards, function (id2)
        return id ~= id2 and Fk:getCardById(id).number == Fk:getCardById(id2).number
      end) ~= nil
    end)
    if #get > 0 and not player.dead then
      local result = room:askToPoxi(player, {
        poxi_type = qilin.name,
        data = {
          { qilin.name, cards },
        },
        extra_data = {
          get = get,
        },
        cancelable = false,
      })
      -- fill in (or complete) the choice: one card for every repeated number
      result = table.filter(result or {}, function (id)
        return table.contains(get, id)
      end)
      local chosen = {}
      for _, id in ipairs(result) do
        chosen[Fk:getCardById(id).number] = true
      end
      for _, id in ipairs(get) do
        local num = Fk:getCardById(id).number
        if not chosen[num] then
          chosen[num] = true
          table.insert(result, id)
        end
      end
      room:moveCardTo(result, Player.Hand, player, fk.ReasonJustMove, qilin.name, nil, true, player)
    else
      room:delay(1000)
    end
    room:cleanProcessingArea(cards)
  end,
})

-- AI：脱离濒死后亮九张牌，白拿，总是发动
qilin:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return qilin
