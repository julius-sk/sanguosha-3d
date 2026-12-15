-- General: 管辂 (tj043__guanlu) / Skill: 命戒
-- original
-- 判断（待用户确认）：「弃置两张不同类别/花色/字数的手牌」＝两张牌在你选的那一项上互不相同；
--   伤害来源没有这样的两张手牌时只能失去体力；选择弃牌后中途取消则自动弃置一组合法的牌。
local U12 = require "packages.tujian.pkg.part12.p12_util"

local mingjie = fk.CreateSkill {
  name = "tj043__mingjie",
}

Fk:loadTranslationTable{
  ["tj043__mingjie"] = "命戒",
  [":tj043__mingjie"] = "当你受到伤害后，你可以选择类别/花色/字数，伤害来源弃置两张不同类别/花色/字数的手牌或者失去1点体力。",

  ["#tj043__mingjie-dim"] = "命戒：你可以选择一项，令 %dest 弃置两张该项不同的手牌或失去1点体力",
  ["tj043__mingjie_discard"] = "弃置两张%arg不同的手牌",
  ["tj043__mingjie_lose"] = "失去1点体力",
  ["#tj043__mingjie-choice"] = "命戒：弃置两张%arg不同的手牌，或失去1点体力",
  ["#tj043__mingjie-card1"] = "命戒：选择第一张要弃置的手牌（之后再选一张%arg不同的）",
  ["#tj043__mingjie-card2"] = "命戒：选择第二张要弃置的手牌（%arg须与第一张不同）",
}

local function discardable(p)
  return table.filter(p:getCardIds("h"), function(id) return not p:prohibitDiscard(id) end)
end

--- 能与 id 组成一对的牌
local function partners(p, id, dim)
  local v = U12.dimValue(Fk:getCardById(id), dim)
  return table.filter(discardable(p), function(i)
    return i ~= id and U12.dimValue(Fk:getCardById(i), dim) ~= v
  end)
end

local function firsts(p, dim)
  return table.filter(discardable(p), function(id) return #partners(p, id, dim) > 0 end)
end

mingjie:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mingjie.name) and data.from and not data.from.dead
  end,
  on_cost = function(self, event, target, player, data)
    local choice = player.room:askToChoice(player, {
      choices = { "tj12_dim_type", "tj12_dim_suit", "tj12_dim_len" },
      skill_name = mingjie.name,
      prompt = "#tj043__mingjie-dim::" .. data.from.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { data.from }, dim = choice:sub(#"tj12_dim_" + 1) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    local dim = event:getCostData(self).dim
    local dimName = "tj12_dim_" .. dim
    local first = firsts(from, dim)
    local choice = "tj043__mingjie_lose"
    if #first > 0 then
      choice = room:askToChoice(from, {
        choices = { "tj043__mingjie_discard:::" .. dimName, "tj043__mingjie_lose" },
        skill_name = mingjie.name,
        prompt = "#tj043__mingjie-choice:::" .. dimName,
      })
    end
    if choice:startsWith("tj043__mingjie_discard") then
      local c1 = room:askToCards(from, {
        min_num = 1, max_num = 1, include_equip = false, skill_name = mingjie.name,
        pattern = U12.idPattern(first), prompt = "#tj043__mingjie-card1:::" .. dimName, cancelable = true,
      })[1] or first[1]
      local second = partners(from, c1, dim)
      local c2 = room:askToCards(from, {
        min_num = 1, max_num = 1, include_equip = false, skill_name = mingjie.name,
        pattern = U12.idPattern(second), prompt = "#tj043__mingjie-card2:::" .. dimName, cancelable = true,
      })[1] or second[1]
      room:throwCard({ c1, c2 }, mingjie.name, from, from)
    else
      room:loseHp(from, 1, mingjie.name)
    end
  end,
})

-- AI：伤害来源是敌人才发动（选「类别」，最难凑出两张不同的牌）；被命戒时手牌多于 2 或体力不多于 2 就弃牌，否则失去体力；
-- 弃牌时弃最不值钱的。
mingjie:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, prompt, player = ai.data[1], ai.data[6] or "", ai.player
    if prompt:startsWith("#tj043__mingjie-dim") then
      local from = ai.room:getPlayerById(tonumber(prompt:split(":")[3]) or -1)
      if from and ai:isEnemy(from) then return { "tj12_dim_type" }, 1 end
      return { table.contains(choices, "Cancel") and "Cancel" or choices[1] }, 0
    end
    local lose = table.contains(choices, "tj043__mingjie_lose") and player.hp > 2 and player:getHandcardNum() <= 2
    if lose then return { "tj043__mingjie_lose" }, 1 end
    return { choices[1] }, 1
  end,
})
mingjie:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return mingjie
