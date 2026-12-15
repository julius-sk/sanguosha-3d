-- General: 陈式 (tj171__chenshi)
-- Skill: 随战 (tj171__suizhan)
-- original

local suizhan = fk.CreateSkill {
  name = "tj171__suizhan",
}

Fk:loadTranslationTable{
  ["tj171__suizhan"] = "随战",
  [":tj171__suizhan"] = "你回合内的手牌上限增加你本回合造成的伤害值。当你受到伤害后，你可以调整“擎北”选择的花色。",

  ["#tj171__suizhan-choice"] = "随战：你可以重新选择“擎北”的花色（本轮你不能使用这些花色的牌）",
  ["@tj171__suizhan-turn"] = "随战",
}

suizhan:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(suizhan.name) and player:hasSkill("tj171__qingbei", true)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = room:askToChoices(player, {
      choices = { "log_spade", "log_heart", "log_club", "log_diamond" },
      min_num = 1,
      max_num = 4,
      skill_name = suizhan.name,
      prompt = "#tj171__suizhan-choice",
      cancelable = true,
    })
    if #choices > 0 then
      event:setCostData(self, { choice = choices })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = event:getCostData(self).choice
    room:setPlayerMark(player, "@tj171__qingbei-round", choices)
    local all = player:getTableMark("tj171__qingbei_all-round")
    table.insertTableIfNeed(all, choices)
    room:setPlayerMark(player, "tj171__qingbei_all-round", all)
  end,
})

suizhan:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(suizhan.name, true) and player.room.current == player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj171__suizhan-turn", data.damage)
  end,
})

suizhan:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(suizhan.name) and Fk:currentRoom().current == player then
      return player:getMark("@tj171__suizhan-turn")
    end
  end,
})

-- 重新选“擎北”花色：本轮累计花色只增不减（摸得更多），禁手里没有的花色（最多两种），
-- 四种都有就禁张数最少的一种（同数时不禁红桃）。与擎北的 AI 相同。
local suits = { "log_spade", "log_heart", "log_club", "log_diamond" }
suizhan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local count = {}
    for _, s in ipairs(suits) do count[s] = 0 end
    for _, id in ipairs(ai.player:getCardIds("h")) do
      local s = Fk:getCardById(id):getSuitString(true)
      if count[s] then count[s] = count[s] + 1 end
    end
    local ret = table.filter(ai.data[1], function(s) return count[s] == 0 end)
    if #ret > 0 then return table.slice(ret, 1, 3), 1 end
    local best
    for _, s in ipairs(ai.data[1]) do
      if count[s] and (not best or count[s] < count[best] or (count[s] == count[best] and best == "log_heart")) then
        best = s
      end
    end
    return { best }, 1
  end,
})

return suizhan
