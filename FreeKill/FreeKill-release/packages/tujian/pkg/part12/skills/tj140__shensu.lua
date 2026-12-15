-- General: 夏侯霸 (tj140__xiahouba) / Skill: 神速（由豹变获得）
-- adapted from ol/pkg/ol_ex/skills/shensu.lua (FreeKill community package, GPL-3.0)
-- 改动：第 2 项只跳过出牌阶段（不弃装备）；视为使用的是「任意【杀】」：普通/火/雷/冰/毒任选一种。
local U12 = require "packages.tujian.pkg.part12.p12_util"

local shensu = fk.CreateSkill {
  name = "tj140__shensu",
}

Fk:loadTranslationTable{
  ["tj140__shensu"] = "神速",
  [":tj140__shensu"] = "你可以选择至多三项：1.跳过判定阶段和摸牌阶段；2.跳过出牌阶段；3.跳过弃牌阶段并翻面。你每选择一项，便视为你使用一张无距离限制的任意【杀】。",

  ["#tj140__shensu1"] = "神速：你可以跳过判定阶段和摸牌阶段，视为使用一张无距离限制的任意【杀】",
  ["#tj140__shensu2"] = "神速：你可以跳过出牌阶段，视为使用一张无距离限制的任意【杀】",
  ["#tj140__shensu3"] = "神速：你可以跳过弃牌阶段并翻面，视为使用一张无距离限制的任意【杀】",
}

local INDEX = { [Player.Judge] = 1, [Player.Play] = 2, [Player.Discard] = 3 }

shensu:addEffect(fk.EventPhaseChanging, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(shensu.name) and not data.skipped and INDEX[data.phase] then
      if data.phase == Player.Judge and not player:canSkip(Player.Draw) then return end
      return true
    end
  end,
  on_cost = function(self, event, target, player, data)
    local use = player.room:askToUseVirtualCard(player, {
      name = U12.slashKinds(),
      skill_name = shensu.name,
      prompt = "#tj140__shensu" .. INDEX[data.phase],
      cancelable = true,
      skip = true,
      extra_data = { bypass_distances = true, bypass_times = true, extraUse = true },
    })
    if use then
      event:setCostData(self, { use = use, tos = use.tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.skipped = true
    if data.phase == Player.Judge then
      player:skip(Player.Draw)
    elseif data.phase == Player.Discard then
      player:turnOver()
    end
    if player.dead then return end
    local use = event:getCostData(self).use
    use.tos = table.filter(use.tos, function(p) return not p.dead end)
    if #use.tos > 0 then
      room:useCard(use)
    end
  end,
})

-- AI：视为【杀】的收益要超过所跳过阶段的代价（摸牌阶段约两张牌；出牌阶段按手牌数；翻面按翻面收益，扣掉省下的弃牌）
shensu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player, prompt = ai.player, ai.data[2] or ""
    local cost = 0
    if prompt:endsWith("1") then
      cost = #player:getCardIds("j") > 0 and 0 or 150
    elseif prompt:endsWith("2") then
      cost = 60 * player:getHandcardNum()
    elseif prompt:endsWith("3") then
      local excess = math.max(0, player:getHandcardNum() - player:getMaxCards())
      cost = -ai:getBenefitOfEvents(function(logic) logic:turnOver(player) end) - 40 * excess
    end
    return U12.aiVirtualThink(self, ai, cost)
  end,
})

return shensu
