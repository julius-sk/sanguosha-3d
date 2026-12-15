-- General: tj322__jieliuyan (界刘焉)  Skill: 立牧
-- adapted from tenyear/pkg/tenyear_xinghuo/skills/limu.lua (FreeKill community package, GPL-3.0)

local tj322__limu = fk.CreateSkill {
  name = "tj322__limu",
}

Fk:loadTranslationTable{
  ["tj322__limu"] = "立牧",
  [":tj322__limu"] = "出牌阶段，你可以将一张♦牌当【乐不思蜀】对你使用，然后你回复1点体力；若你的判定区里有牌，则①你对攻击范围内的其他角色使用牌无次数和距离限制; ②其他角色计算与你的距离+X （X为你判定区的牌数）; ③其他角色对你造成伤害后，你可以交换你们判定区的牌。",

  ["#tj322__limu-swap"] = "立牧：是否与 %dest 交换判定区的牌？",
  ["#tj322__limu"] = "立牧：将一张<font color='red'>♦</font>牌当【乐不思蜀】对自己使用，然后回复1点体力",

}

tj322__limu:addEffect("active", {
  anim_type = "control",
  prompt = "#tj322__limu",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return not player:hasDelayedTrick("indulgence") and not table.contains(player.sealedSlots, Player.JudgeSlot)
  end,
  target_filter = Util.FalseFunc,
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 and Fk:getCardById(to_select).suit == Card.Diamond then
      local card = Fk:cloneCard("indulgence")
      card:addSubcard(to_select)
      return not player:prohibitUse(card) and not player:isProhibited(player, card)
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:useVirtualCard("indulgence", effect.cards, player, player, tj322__limu.name)
    if player:isWounded() and not player.dead then
      room:recover{
        who = player,
        num = 1,
        skillName = tj322__limu.name,
      }
    end
  end,
})

tj322__limu:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj322__limu.name) and #player:getCardIds("j") > 0 and
      table.find(data.tos, function (p)
        return player:inMyAttackRange(p)
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

tj322__limu:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and player:hasSkill(tj322__limu.name) and #player:getCardIds("j") > 0 and to and player:inMyAttackRange(to)
  end,
  bypass_distances = function(self, player, skill, card, to)
    return card and player:hasSkill(tj322__limu.name) and #player:getCardIds("j") > 0 and to and player:inMyAttackRange(to)
  end,
})

-- ②其他角色计算与你的距离+X（X为你判定区的牌数）
tj322__limu:addEffect("distance", {
  correct_func = function(self, from, to)
    if from ~= to and to:hasSkill(tj322__limu.name) then
      return #to:getCardIds("j")
    end
  end,
})

-- ③判定区有牌时，其他角色对你造成伤害后，你可以交换你们判定区的牌
tj322__limu:addEffect(fk.Damaged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj322__limu.name) and #player:getCardIds("j") > 0 and
      data.from and data.from ~= player and not data.from.dead and
      not table.contains(data.from.sealedSlots, Player.JudgeSlot)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = tj322__limu.name,
      prompt = "#tj322__limu-swap::" .. data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:swapAllCards(player, { player, data.from }, tj322__limu.name, "j")
  end,
})

-- AI：受伤时把最不值钱的♦当【乐不思蜀】贴自己并回血（下回合大概率跳出牌是代价，所以不受伤不用）。
tj322__limu:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 8,
  think = function(self, ai)
    if not ai.player:isWounded() then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    if Fk:getCardById(cards[1]).trueName == "peach" then return nil end
    return { { cards[1] }, {} }, 120
  end,
})

-- 被敌人伤害后：自己判定区的牌不比对方少就交换（把【乐不思蜀】等甩给对方）
tj322__limu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")
    local from = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return from ~= nil and ai:isEnemy(from) and #ai.player:getCardIds("j") >= #from:getCardIds("j")
  end,
})

return tj322__limu
