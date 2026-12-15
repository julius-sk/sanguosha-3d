-- General: 谋卢植 (tj321__mouluzhi) / Skill: 明任 (tj321__mingren)
-- adapted from mobile/pkg/mobile_mougong/skills/mingren.lua (FreeKill community packages, GPL-3.0)
-- 与官方的区别：摸三张；“任”扣置；替换的时机是“任”被明置后（由〖贞良〗明置，替换写在 ../ren_util.lua 的 R.reveal 里），
-- 必须用一张手牌或牌堆顶的一张牌替换（用户 2026-12-13 改为强制），被替换的“任”收回手牌（同官方〖明任〗的替换）。
local R = require "packages.tujian.pkg.part13.ren_util"

local mingren = fk.CreateSkill{
  name = "tj321__mingren",
}

Fk:loadTranslationTable{
  ["tj321__mingren"] = "明任",
  [":tj321__mingren"] = "游戏开始时，你摸三张牌，然后将一张手牌扣置于你的武将牌上，称为“任”。当你的“任”明置后你将一张手牌或牌堆顶的一张牌扣置替换之。",

  ["tj321__ren"] = "任",
  ["@$tj321__ren_open"] = "明置的任",
  ["#tj321__mingren-put"] = "明任：将一张手牌扣置于武将牌上，称为“任”",
  ["#tj321__mingren-replace"] = "明任：“任”%arg 已明置，你须用一张手牌或牌堆顶的牌扣置替换之",
  ["tj321__mingren_hand"] = "用一张手牌替换",
  ["tj321__mingren_top"] = "用牌堆顶的牌替换",
  ["#tj321__mingren-hand"] = "明任：选择一张手牌扣置为“任”",
}

mingren:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mingren.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(3, mingren.name)
    if player.dead or player:isKongcheng() then return end
    local ids = room:askToCards(player, {
      min_num = 1, max_num = 1, include_equip = false,
      skill_name = mingren.name, prompt = "#tj321__mingren-put", cancelable = false,
    })
    if #ids > 0 then
      R.cover(player, ids[1], mingren.name)
    end
  end,
})

-- “任”离开武将牌后清除明置记录
mingren:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    return #player:getTableMark(R.OPEN) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local pile = player:getPile(R.PILE)
    local open = table.filter(player:getTableMark(R.OPEN), function(id) return table.contains(pile, id) end)
    player.room:setPlayerMark(player, R.OPEN, #open > 0 and open or 0)
  end,
})

-- AI：扣置/替换用最不值钱的手牌；替换时优先用牌堆顶（被替换的“任”收回手牌，等于多一张牌）
mingren:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
mingren:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    return { table.contains(choices, "tj321__mingren_top") and "tj321__mingren_top" or choices[1] }, 1
  end,
})

return mingren
