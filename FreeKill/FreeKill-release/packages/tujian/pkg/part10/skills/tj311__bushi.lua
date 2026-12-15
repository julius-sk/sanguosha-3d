-- General: 张鲁 (tj311__zhanglu) / Skill: 布施 (tj311__bushi)
-- 改判的部分 adapted from ol/pkg/xinghe/skills/midao.lua (GPL-3.0)；其余 original。「米」见 pkg/part10/mi_util.lua
-- 取舍：「米的数量变化时」按一次移动结算完后比较前后数量（一次放进五张只算变化一次）；
-- 变化后「米」数为 0 时没有牌可看。看完其余的牌按原顺序留在牌堆顶。
local bushi = fk.CreateSkill {
  name = "tj311__bushi",
}

Fk:loadTranslationTable{
  ["tj311__bushi"] = "布施",
  [":tj311__bushi"] = "当一名角色的判定牌生效前，你可以打出一张“米”代替之。当米的数量变化时，你可以观看牌堆顶“米”数张牌然后获得其中一张。",

  ["#tj311__bushi-ask"] = "布施：你可以打出一张“米”修改 %dest 的“%arg”判定",
  ["#tj311__bushi-look"] = "布施：“米”的数量变化了，你可以观看牌堆顶%arg张牌并获得其中一张",
  ["#tj311__bushi-get"] = "布施：获得其中一张牌",
  ["tj311__bushi_top"] = "牌堆顶",
}

local M = require "packages.tujian.pkg.part10.mi_util"
local LAST = "tj311_mi_last" -- 角色标记：上次看到的「米」数

bushi:addEffect(fk.AskForRetrial, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(bushi.name) and #M.rice(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local rice = M.rice(player)
    local in_judge = table.filter(rice, function(id) return table.contains(player:getCardIds("j"), id) end)
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = bushi.name,
      pattern = tostring(Exppattern{ id = rice }),
      prompt = "#tj311__bushi-ask::" .. target.id .. ":" .. data.reason,
      cancelable = true,
      expand_pile = in_judge,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:changeJudge{
      card = Fk:getCardById(event:getCostData(self).cards[1]),
      player = player,
      data = data,
      skillName = bushi.name,
      response = true,
    }
  end,
})

bushi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  trigger_times = function(self, event, target, player, data)
    return 1
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(bushi.name) and #M.rice(player) ~= player:getMark(LAST)
  end,
  on_trigger = function(self, event, target, player, data)
    player.room:setPlayerMark(player, LAST, #M.rice(player))
    if #M.rice(player) > 0 then
      self:doCost(event, target, player, data)
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = bushi.name,
      prompt = "#tj311__bushi-look:::" .. #M.rice(player),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = #M.rice(player)
    if n == 0 then return end
    local ids = room:getNCards(n)
    if #ids == 0 then return end
    local id = room:askToChooseCard(player, {
      target = player,
      flag = { card_data = { { "tj311__bushi_top", ids } } },
      skill_name = bushi.name,
      prompt = "#tj311__bushi-get",
    }) or ids[1]
    room:obtainCard(player, id, false, fk.ReasonJustMove, player, bushi.name)
  end,
})

-- AI：观看牌堆顶并获得一张是纯收益，总是发动。
bushi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- 改判：只处理【乐不思蜀】【兵粮寸断】【闪电】。判定对友方不利（或对敌方有利）且有一张“米”能翻转结果时打出它。
local function judgeGood(reason, card)
  if reason == "indulgence" then return card.suit == Card.Heart end
  if reason == "supply_shortage" then return card.suit == Card.Club end
  if reason == "lightning" then return not (card.suit == Card.Spade and card.number >= 2 and card.number <= 9) end
end
bushi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4] or {}
    if data.skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Judge, true)
    if not e then return {}, 0 end
    local judge = e.data
    if judgeGood(judge.reason, judge.card) == nil then return {}, 0 end
    local want = ai:isFriend(judge.who)
    if judgeGood(judge.reason, judge.card) == want then return {}, 0 end
    for _, id in ipairs(ai:getEnabledCards()) do
      if judgeGood(judge.reason, Fk:getCardById(id)) == want then return { id }, 1 end
    end
    return {}, 0
  end,
})

return bushi
