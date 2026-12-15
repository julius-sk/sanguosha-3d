-- General: 陈式 (tj171__chenshi)
-- Skill: 擎北 (tj171__qingbei)
-- original

local qingbei = fk.CreateSkill {
  name = "tj171__qingbei",
}

Fk:loadTranslationTable{
  ["tj171__qingbei"] = "擎北",
  [":tj171__qingbei"] = "每轮开始时，你可令自己本轮无法使用任意种花色的牌，然后本轮你使用或打出手牌后，摸本轮“擎北”选择过的花色数的牌。",

  ["#tj171__qingbei-choice"] = "擎北：你可以选择任意种花色，本轮你不能使用这些花色的牌，本轮使用或打出手牌后摸牌",
  ["@tj171__qingbei-round"] = "擎北",
}

qingbei:addEffect(fk.RoundStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qingbei.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = room:askToChoices(player, {
      choices = { "log_spade", "log_heart", "log_club", "log_diamond" },
      min_num = 1,
      max_num = 4,
      skill_name = qingbei.name,
      prompt = "#tj171__qingbei-choice",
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
    -- current forbidden suits (shown) and every suit chosen this round (counted)
    room:setPlayerMark(player, "@tj171__qingbei-round", choices)
    room:setPlayerMark(player, "tj171__qingbei_all-round", table.simpleClone(choices))
  end,
})

local draw_spec = {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and
      #player:getTableMark("tj171__qingbei_all-round") > 0 and
      data:isUsingHandcard(player)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(#player:getTableMark("tj171__qingbei_all-round"), qingbei.name)
  end,
}
qingbei:addEffect(fk.CardUseFinished, draw_spec)
qingbei:addEffect(fk.CardRespondFinished, draw_spec)

qingbei:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and table.contains(player:getTableMark("@tj171__qingbei-round"), card:getSuitString(true))
  end,
})

-- 禁手里没有的花色（最多两种）；四种都有就禁张数最少的一种（同数时不禁红桃）。
-- 随战（tj171__suizhan）里有同样的一份。
local suits = { "log_spade", "log_heart", "log_club", "log_diamond" }
local function pickSuits(ai)
  local count = {}
  for _, s in ipairs(suits) do count[s] = 0 end
  for _, id in ipairs(ai.player:getCardIds("h")) do
    local s = Fk:getCardById(id):getSuitString(true)
    if count[s] then count[s] = count[s] + 1 end
  end
  local ret = table.filter(ai.data[1], function(s) return count[s] == 0 end)
  if #ret > 0 then return table.slice(ret, 1, 3) end
  local best
  for _, s in ipairs(ai.data[1]) do
    if count[s] and (not best or count[s] < count[best] or (count[s] == count[best] and best == "log_heart")) then
      best = s
    end
  end
  return { best }
end
qingbei:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    return pickSuits(ai), 1
  end,
})

return qingbei
