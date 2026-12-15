-- General: 军王平 (tj123__junwangping) / Skill: 兵略 (tj123__binglve)  -- original
-- ②「令此牌效果对该目标额外执行一次」：照引擎「额外结算一次」的做法（UseCardData.additionalEffectToPlayer /
-- changeEffectTimes，见 ltk/server/events/usecard.lua 的逐目标生效循环、mini 襄智/图荆）——对该目标再走一次
-- 同一张牌的生效事件（room:doCardEffect，CardEffectData 带原来的 use、子目标、额外伤害/回复），
-- 不是再使用一次：没有新的使用/指定目标时机，不计次数；锦囊照常可以被【无懈可击】（引擎的额外生效也会再问）。
-- 引擎那个字段只能在生效循环结束前改，而本技能在「结算完成后」才发动，所以这里自己补一次生效。
local S = require "packages.tujian.pkg.summon_util"

local binglve = fk.CreateSkill {
  name = "tj123__binglve",
}

Fk:loadTranslationTable{
  ["tj123__binglve"] = "兵略",
  [":tj123__binglve"] = "①当你失去手牌后，你可以将“无当飞军”单位的座次向左或右移动1。②每回合每种颜色限一次，当你使用牌结算完成后，如果“无当飞军”和此牌其中一个目标的距离与你和该目标的距离相等时，你可令此牌效果对该目标额外执行一次，然后你摸该距离张牌。你因此法摸的牌无次数限制且不计入手牌上限。",
  ["#tj123__binglve-again"] = "兵略：你可以令%arg对一名与你和“无当飞军”距离相等的目标额外执行一次，然后摸等同于该距离的牌",
  ["@@tj123__binglve-inhand"] = "兵略",
}

local UNIT = "tj123__wudangfeijun"

binglve:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(binglve.name) or #S.unitsOf(player, UNIT) == 0 then return false end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then return true end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    for _, unit in ipairs(S.unitsOf(player, UNIT)) do
      if player.dead then break end
      S.askShift(player, unit, binglve.name)
    end
  end,
})

local function equalTargets(player, data)
  local units = S.unitsOf(player, UNIT)
  return table.filter(data.tos or {}, function(p)
    return not p.dead and p ~= player and table.find(units, function(u)
      return u ~= p and u:distanceTo(p) == player:distanceTo(p)
    end) ~= nil
  end)
end

binglve:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(binglve.name) and data.card.color ~= Card.NoColor and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      not table.contains(player:getTableMark("tj123__binglve_colors-turn"), data.card.color) and
      #equalTargets(player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(player, {
      targets = equalTargets(player, data),
      min_num = 1,
      max_num = 1,
      prompt = "#tj123__binglve-again:::" .. data.card:toLogString(),
      skill_name = binglve.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMark(player, "tj123__binglve_colors-turn", data.card.color)
    local n = player:distanceTo(to)
    -- 借刀杀人这类有子目标的牌：沿用这名目标原来的子目标（例如借刀里被杀的人，已死的去掉）
    local sub = table.filter(data:getSubTos(to), function(p) return not p.dead end)
    if not to.dead then
      room:doCardEffect(CardEffectData:new{
        from = data.from,
        to = to,
        tos = data.tos,
        subTos = data.subTos,
        subTargets = sub,
        card = data.card,
        use = data,
        additionalDamage = data.additionalDamage,
        additionalRecover = data.additionalRecover,
        prohibitedCardNames = data.prohibitedCardNames,
        extra_data = data.extra_data,
      })
    end
    if not player.dead and n > 0 then
      player:drawCards(n, binglve.name, nil, "@@tj123__binglve-inhand")
    end
  end,
})

binglve:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and not card:isVirtual() and card:getMark("@@tj123__binglve-inhand") > 0
  end,
})

binglve:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and not data.card:isVirtual() and data.card:getMark("@@tj123__binglve-inhand") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

binglve:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark("@@tj123__binglve-inhand") > 0
  end,
})

-- AI ①（移动无当飞军 1 格）：迁射本轮未发动时，与相邻的敌人交换（之后可对其迁射）；
-- 否则与王平本人交换（山隐：回血、王平摸牌）；都没有就不动。
binglve:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local prompt = ai.data[6] or ""
    local unit = ai.room:getPlayerById(tonumber(prompt:split(":")[2]) or 0)
    if not (unit and table.contains(choices, "tj_summon_shift_next")) then
      return { table.contains(choices, "Cancel") and "Cancel" or choices[1] }, 0
    end
    local player = ai.player
    local nxt, lst = unit:getNextAlive(), unit:getLastAlive()
    if player:usedSkillTimes("tj123__qianshe", Player.HistoryRound) == 0 and player:hasSkill("tj123__qianshe") then
      if nxt ~= player and ai:isEnemy(nxt) then return { "tj_summon_shift_next" }, 1 end
      if lst ~= player and ai:isEnemy(lst) then return { "tj_summon_shift_last" }, 1 end
    end
    if nxt == player then return { "tj_summon_shift_next" }, 1 end
    if lst == player then return { "tj_summon_shift_last" }, 1 end
    return { "Cancel" }, 0
  end,
})
-- AI ②（令此牌效果对一名目标再执行一次）：推演对该目标再走一次此牌的生效事件 + 摸牌，取最大且为正者。
binglve:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e then return {}, 0 end
    local use = e.data
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      -- 这名目标现在已经不会被此牌影响（例如【过河拆桥】拆光了它的牌、【借刀杀人】拿走了它的武器）时，
      -- 再执行一次不会有效果，只算摸牌；也不能拿去推演：牌的 AI 默认目标合法，
      -- 拆桥的 AI 会对空区域选出 -1 号牌再弃置，触发「Attempt to throw card from false owner!」。
      local v = 0
      if use.card.skill:modTargetFilter(ai.player, p, {}, use.card, { bypass_distances = true }) then
        local sub = table.filter(use:getSubTos(p), function(q) return not q.dead end)
        v = ai:getBenefitOfEvents(function(logic)
          logic:doCardEffect(CardEffectData:new{
            from = use.from, to = p, tos = use.tos, subTos = use.subTos, subTargets = sub,
            card = use.card, use = use, additionalDamage = use.additionalDamage,
            additionalRecover = use.additionalRecover, extra_data = use.extra_data,
          })
        end)
      end
      v = v + 30 * ai.player:distanceTo(p) -- 之后摸「距离」张牌
      if v > best_val then best, best_val = p, v end
    end
    if best then return { best }, best_val end
    return {}, 0
  end,
})

return binglve
