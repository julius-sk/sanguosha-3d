-- General: 威曹丕 (tj016__weicaopi)
-- Skill: 典论 (tj016__dianlun)
-- adapted from tenyear/pkg/tenyear_wei/skills/dianlun.lua (GPL-3.0)
local tj016__dianlun = fk.CreateSkill {
  name = "tj016__dianlun",
}

Fk:loadTranslationTable {
  ["tj016__dianlun"] = "典论",
  [":tj016__dianlun"] = "出牌阶段限一次，你可以弃置任意张点数构成等差数列的手牌，然后摸等量的牌（你本回合使用这些牌不受“肃纲”选项2的限制且无距离和次数限制）。",

  ["#tj016__dianlun"] = "典论：弃置任意张点数构成等差数列的手牌，摸等量的牌",
  ["#tj016__dianlun_update"] = "典论：弃置任意张点数构成等差数列的手牌，摸两倍数量的牌",
  ["@@tj016__dianlun-inhand-turn"] = "典论",
}

tj016__dianlun:addEffect("active", {
  anim_type = "drawcard",
  prompt = function(self, player, selected_cards, selected_targets)
    if player:getMark("tj016__dianlun_update-turn") > 0 then
      return "#tj016__dianlun_update"
    else
      return "#tj016__dianlun"
    end
  end,
  min_card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj016__dianlun.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    if table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select) and
        Fk:getCardById(to_select).number > 0 then
      if #selected < 2 then
        return true
      else
        if player:getMark("tj016__dianlun_limited") > 0 and #selected == 3 then return end
        local nums = table.map(selected, function(id)
          return Fk:getCardById(id).number
        end)
        table.insert(nums, Fk:getCardById(to_select).number)
        table.sort(nums)
        for i = 2, #nums - 1 do
          if nums[i + 1] - nums[i] ~= nums[i] - nums[i - 1] then
            return false
          end
        end
        return true
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, tj016__dianlun.name, player, player)
    if player.dead then return end
    player:drawCards(#effect.cards * (player:getMark("tj016__dianlun_update-turn") > 0 and 2 or 1),
      tj016__dianlun.name, nil, "@@tj016__dianlun-inhand-turn")
  end,
})

tj016__dianlun:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and not data.card:isVirtual() and data.card:hasMark("@@tj016__dianlun-inhand-turn")
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end
})

tj016__dianlun:addEffect("targetmod", {
  bypass_times = function(self, player, skill_name, scope, card, to)
    return card and card:getMark("@@tj016__dianlun-inhand-turn") > 0
  end,
  bypass_distances = function(self, player, skill_name, card)
    return card and card:getMark("@@tj016__dianlun-inhand-turn") > 0
  end,
})

-- AI：在不值钱的手牌（不含【桃】）里找最长的点数等差数列弃掉换牌；被“颂威”限制时最多三张
tj016__dianlun:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local cands = table.filter(player:getCardIds("h"), function(id)
      local c = Fk:getCardById(id)
      return c.number > 0 and c.trueName ~= "peach" and not player:prohibitDiscard(id)
    end)
    if #cands == 0 then return end
    ai:sortCards(cands, "keep_value")
    cands = table.slice(cands, 1, math.min(6, #cands) + 1)
    local cap = player:getMark("tj016__dianlun_limited") > 0 and 3 or 99
    local best = { cands[1] }
    for i = 1, #cands do
      for j = i + 1, #cands do
        local a, b = Fk:getCardById(cands[i]).number, Fk:getCardById(cands[j]).number
        local lo, d = math.min(a, b), math.abs(a - b)
        local set, used = {}, {}
        if d == 0 then
          for _, id in ipairs(cands) do
            if Fk:getCardById(id).number == lo and #set < cap then table.insert(set, id) end
          end
        else
          local num = lo
          while #set < cap do
            local id = table.find(cands, function(cid)
              return not used[cid] and Fk:getCardById(cid).number == num
            end)
            if not id then break end
            used[id] = true
            table.insert(set, id)
            num = num + d
          end
        end
        if #set > #best then best = set end
      end
    end
    local per = player:getMark("tj016__dianlun_update-turn") > 0 and 40 or 15
    return { best, {} }, per * #best
  end,
})

return tj016__dianlun
