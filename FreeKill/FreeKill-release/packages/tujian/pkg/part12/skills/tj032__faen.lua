-- General: 谋陈群 (tj032__mouchenqun) / Skill: 法恩
-- original
-- 判断（待用户确认）：
--   * 「使用一张牌后」改在使用时（fk.CardUsing）询问——额外结算必须在此牌生效前加上；只对基本牌和普通锦囊有效；
--   * 明置至少两张手牌（X=1 时额外结算 0 次，没有意义）；明置用全局的 @@tj_shown-inhand；
--   * 数列不看顺序：点数能排成等差（含公差 0）、等比（公比可为分数）或广义斐波那契（从第三项起每项等于前两项之和）即可；
--   * 满足后「你可以令」再问一次是否额外结算。
local U12 = require "packages.tujian.pkg.part12.p12_util"

local faen = fk.CreateSkill {
  name = "tj032__faen",
}

Fk:loadTranslationTable{
  ["tj032__faen"] = "法恩",
  [":tj032__faen"] = "每回合限一次，当你使用一张牌时，你可以明置X张手牌，若这些牌的点数满足等差、等比或广义斐波那契数列，你可以令此牌额外结算X-1次。",

  ["#tj032__faen-show"] = "法恩：你可以明置至少两张手牌，若点数成等差、等比或广义斐波那契数列，%arg 可额外结算X-1次",
  ["#tj032__faen-extra"] = "法恩：是否令 %arg 额外结算 %arg2 次？",
  ["#tj032__faen-fail"] = "%from 明置的牌点数不成数列",
}

local isSequence = U12.isSequence

faen:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(faen.name) and
      player:usedSkillTimes(faen.name, Player.HistoryTurn) == 0 and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      player:getHandcardNum() >= 2
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 2,
      max_num = player:getHandcardNum(),
      include_equip = false,
      skill_name = faen.name,
      prompt = "#tj032__faen-show:::" .. data.card:toLogString(),
      cancelable = true,
    })
    if #cards >= 2 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    for _, id in ipairs(cards) do
      room:setCardMark(Fk:getCardById(id), "@@tj_shown-inhand", 1)
    end
    player:showCards(cards)
    local nums = table.map(cards, function(id) return Fk:getCardById(id).number end)
    if not isSequence(nums) then
      room:sendLog{ type = "#tj032__faen-fail", from = player.id, toast = true }
      return
    end
    local x = #cards
    if room:askToSkillInvoke(player, {
        skill_name = faen.name,
        prompt = "#tj032__faen-extra:::" .. data.card:toLogString() .. ":" .. (x - 1),
      }) then
      data.additionalEffect = (data.additionalEffect or 0) + x - 1
    end
  end,
})

-- AI：用【杀】、【桃】或非伤害/伤害的普通锦囊（不含【无懈可击】）时发动：明置能排成数列的最多手牌（任意两张都是等差数列）
local FAEN_SKIP = { "jink", "nullification", "analeptic" }
local function bestSeq(ids)
  local best = {}
  local n = #ids
  for i = 1, n do
    for j = i + 1, n do
      local set = { ids[i], ids[j] }
      for k = 1, n do
        if k ~= i and k ~= j then
          local try = table.simpleClone(set)
          table.insert(try, ids[k])
          if isSequence(table.map(try, function(id) return Fk:getCardById(id).number end)) then set = try end
        end
      end
      if #set > #best then best = set end
    end
  end
  return best
end
faen:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if use and table.contains(FAEN_SKIP, use.data.card.trueName) then return {}, 0 end
    local ids = ai:getEnabledCards()
    if #ids > 7 then ids = table.slice(ids, 1, 8) end
    local set = bestSeq(ids)
    if #set < 2 then return {}, 0 end
    return set, 1
  end,
})
faen:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return faen
