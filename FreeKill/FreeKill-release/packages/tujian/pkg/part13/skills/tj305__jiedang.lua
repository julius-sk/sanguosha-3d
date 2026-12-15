-- General: 谋张让 (tj305__mouzhangrang) / Skill: 结党 (tj305__jiedang)
-- original。读法（见 status.json notes，待用户确认）：
-- * 候选牌：本回合因使用 / 打出 / 弃置以外的原因（判定、重铸、拼点、置入等）进入弃牌堆的基本牌和普通锦囊牌，按牌名去重。
-- * 你从中选一张牌的“效果”和一张牌的“目标”：按“目标牌”的选目标规则选目标，再视为对这些目标使用“效果牌”。
-- * “组合效果”= 效果和目标取自两种不同的牌名；此时摸两张牌。两者相同就是视为使用那张牌，不摸牌。
-- * 【闪】【无懈可击】不能主动使用、【借刀杀人】要额外选被杀目标，这三种不作为候选。
local jiedang = fk.CreateSkill{
  name = "tj305__jiedang",
}

Fk:loadTranslationTable{
  ["tj305__jiedang"] = "结党",
  [":tj305__jiedang"] = "每个回合结束时，你可以从本回合所有非因使用、打出、弃置进入弃牌堆的即时牌中选择效果和目标进行组合并视为使用此组合牌，若使用了组合效果则你摸两张牌。",

  ["#tj305__jiedang-effect"] = "结党：你可以选择一张牌的效果（之后再选目标取自哪张牌）",
  ["#tj305__jiedang-target"] = "结党：选择按哪张牌的规则选目标（效果为【%arg】）",
  ["#tj305__jiedang-use"] = "结党：按【%arg】的规则选择目标，视为对其使用【%arg2】",
  ["#tj305__jiedang_log"] = "%from 发动〖结党〗，以【%arg】的目标、【%arg2】的效果组合使用",
}

local EXCLUDE = { "jink", "nullification", "collateral" }

local function candidates(room)
  local names = {}
  room.logic:getEventsOfScope(GameEvent.MoveCards, 999, function(e)
    for _, move in ipairs(e.data) do
      if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonUse and
        move.moveReason ~= fk.ReasonResponse and move.moveReason ~= fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          local c = Fk:getCardById(info.cardId, true)
          if (c.type == Card.TypeBasic or c:isCommonTrick()) and not table.contains(EXCLUDE, c.trueName) then
            table.insertIfNeed(names, c.name)
          end
        end
      end
    end
    return false
  end, Player.HistoryTurn)
  return names
end

jiedang:addEffect(fk.TurnEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiedang.name) and #candidates(player.room) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local names = candidates(room)
    local choices = table.simpleClone(names)
    table.insert(choices, "Cancel")
    local effectName = room:askToChoice(player, {
      choices = choices, skill_name = jiedang.name, prompt = "#tj305__jiedang-effect",
    })
    if effectName == "Cancel" then return false end
    local targetName = room:askToChoice(player, {
      choices = names, skill_name = jiedang.name, prompt = "#tj305__jiedang-target:::" .. effectName,
    })
    local use = room:askToUseVirtualCard(player, {
      name = targetName,
      skill_name = jiedang.name,
      prompt = "#tj305__jiedang-use:::" .. targetName .. ":" .. effectName,
      cancelable = true,
      extra_data = { bypass_times = true, bypass_distances = true, extraUse = true },
      skip = true,
    })
    if use then
      event:setCostData(self, { effect = effectName, target = targetName, tos = use.tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    local tos = table.filter(cost.tos, function(p) return not p.dead end)
    if #tos == 0 then return end
    local card = Fk:cloneCard(cost.effect)
    card.skillName = jiedang.name
    room:sendLog{ type = "#tj305__jiedang_log", from = player.id, arg = cost.target, arg2 = cost.effect, toast = true }
    room:useCard{ from = player, tos = tos, card = card, extraUse = true }
    if cost.effect ~= cost.target and not player.dead then
      player:drawCards(2, jiedang.name)
    end
  end,
})

-- AI：遍历「效果牌 × 目标牌」组合，按目标牌的规则选目标、按效果牌估值（组合不同另加摸两张的收益），最好的组合收益为正才发动
local U12 = require "packages.tujian.pkg.part12.p12_util"
local EX = { bypass_times = true, bypass_distances = true }
local plans = {} -- [player.id] = { effect, target }
jiedang:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local player, prompt = ai.player, ai.data[6] or ""
    local names = table.filter(ai.data[1], function(c) return c ~= "Cancel" end)
    if prompt:startsWith("#tj305__jiedang-target") then
      local plan = plans[player.id]
      if plan and table.contains(names, plan[2]) then return { plan[2] }, 1 end
      return { names[1] }, 0
    end
    names = table.slice(names, 1, 7)
    local best, bv = nil, 0
    for _, e in ipairs(names) do
      for _, t in ipairs(names) do
        local tos, v = U12.aiBestVirtual(ai, { t }, EX, self.skill_name, e)
        if tos then
          v = v + (e ~= t and 80 or 0)
          if v > bv then best, bv = { e, t }, v end
        end
      end
    end
    plans[player.id] = best
    if best then return { best[1] }, bv end
    return { "Cancel" }, 0
  end,
})
jiedang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      local _, r, v = U12.aiForward(self, ai)
      return r, v
    end
    local plan = plans[ai.player.id]
    local extra = ai.data[4] or {}
    local tos, v, name = U12.aiBestVirtual(ai, extra.choices or {}, extra, self.skill_name, plan and plan[1])
    if tos and v > -80 then return { {}, tos, name }, v end
  end,
})

return jiedang
