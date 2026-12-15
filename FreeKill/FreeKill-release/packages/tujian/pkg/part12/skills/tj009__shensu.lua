-- General: 谋夏侯渊 (tj009__mouxiahouyuan) / Skill: 神速
-- adapted from ol/pkg/ol_ex/skills/shensu.lua (FreeKill community package, GPL-3.0)
-- 判断（待用户确认）：
--   * 「副类别」理解为【杀】的种类（普通/火/雷/冰/毒），「本回合未使用过」指你本回合使用过的所有【杀】（含实体牌）；
--   * 第 2 项在出牌阶段开始时发动：先废除一个装备栏并视为使用【杀】，之后本阶段每种类别（基本/锦囊/装备）的牌只能再使用一张，
--     这张视为使用的【杀】不占基本牌的名额；
--   * 若你有「妙才」，视为使用的【杀】先以普通【杀】的样子使用，种类只有你知道；目标猜完、并决定是否出【闪】之后才公开，
--     公开后按真正的种类造成伤害（见下方 BeforeCardEffect / CardEffectCancelledOut）。多目标时对每个目标分别保密、分别公开。
local U12 = require "packages.tujian.pkg.part12.p12_util"

local shensu = fk.CreateSkill {
  name = "tj009__shensu",
}

Fk:loadTranslationTable{
  ["tj009__shensu"] = "神速",
  [":tj009__shensu"] = "你可以做出如下选择：1.跳过判定阶段和摸牌阶段；2.出牌阶段开始时废除一个装备栏且出牌阶段每种类型的牌只能使用一张；3.跳过弃牌阶段并翻面。你每选择一项，便视为你使用一张无距离限制的任意【杀】（副类别本回合未使用过）。",

  ["#tj009__shensu1"] = "神速：你可以跳过判定阶段和摸牌阶段，视为使用一张无距离限制的【杀】",
  ["#tj009__shensu2"] = "神速：你可以废除一个装备栏且本阶段每种类别的牌只能使用一张，视为使用一张无距离限制的【杀】",
  ["#tj009__shensu3"] = "神速：你可以跳过弃牌阶段并翻面，视为使用一张无距离限制的【杀】",
  ["#tj009__shensu-kind"] = "神速：选择【杀】的种类（只有你知道，目标决定是否响应后公开）",
  ["#tj009__shensu-slot"] = "神速：废除一个装备栏",
  ["#tj009__shensu-target"] = "神速：选择【杀】的目标",
  ["@tj009__shensu-phase"] = "神速限牌",
  ["#tj009__shensu-reveal"] = "%from 的神速【杀】公开为 %arg",
  ["#tj009__shensu-reveal-to"] = "%from 的神速【杀】对 %to 公开为 %arg",
}

--- 本回合还能用的【杀】种类
local function kinds(player)
  local used = U12.usedSlashKinds(player)
  return table.filter(U12.slashKinds(), function(n) return not table.contains(used, n) end)
end

local function targets(player)
  local slash = Fk:cloneCard("slash")
  return table.filter(player.room:getOtherPlayers(player, false), function(p)
    return player:canUseTo(slash, p, { bypass_distances = true, bypass_times = true })
  end)
end

--- 选种类和目标。有妙才时种类保密：先按普通【杀】使用，种类放在 extra_data 里
local function askSlash(player, prompt)
  local room = player.room
  local avail = kinds(player)
  if #avail == 0 or #targets(player) == 0 then return end
  if player:hasSkill("tj009__miaocai") then
    local slash = Fk:cloneCard("slash")
    local max_num = slash.skill:getMaxTargetNum(player, slash)
    local tos = room:askToChoosePlayers(player, {
      targets = targets(player),
      min_num = 1,
      max_num = max_num,
      skill_name = shensu.name,
      prompt = prompt,
      cancelable = true,
    })
    if #tos == 0 then return end
    local kind = room:askToChoice(player, {
      choices = avail,
      all_choices = U12.slashKinds(),
      skill_name = shensu.name,
      prompt = "#tj009__shensu-kind",
    })
    return { tos = tos, kind = kind, secret = true }
  end
  local use = room:askToUseVirtualCard(player, {
    name = avail,
    skill_name = shensu.name,
    prompt = prompt,
    cancelable = true,
    skip = true,
    extra_data = { bypass_distances = true, bypass_times = true, extraUse = true },
  })
  if use then
    return { tos = use.tos, kind = use.card.name, use = use }
  end
end

local function doSlash(player, info)
  local room = player.room
  local tos = table.filter(info.tos, function(p) return not p.dead end)
  if #tos == 0 or player.dead then return end
  if info.secret then
    local card = Fk:cloneCard("slash")
    card.skillName = shensu.name
    room:useCard{
      from = player,
      tos = tos,
      card = card,
      extraUse = true,
      extra_data = { tj009__secret_kind = info.kind },
    }
  else
    local use = info.use
    use.tos = tos
    room:useCard(use)
  end
end

-- 第 1、3 项
shensu:addEffect(fk.EventPhaseChanging, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(shensu.name) and not data.skipped and
      (data.phase == Player.Judge or data.phase == Player.Discard) then
      if data.phase == Player.Judge and not player:canSkip(Player.Draw) then return end
      return #kinds(player) > 0 and #targets(player) > 0
    end
  end,
  on_cost = function(self, event, target, player, data)
    local info = askSlash(player, "#tj009__shensu" .. (data.phase == Player.Judge and 1 or 3))
    if info then
      event:setCostData(self, { info = info, tos = info.tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data.skipped = true
    if data.phase == Player.Judge then
      player:skip(Player.Draw)
    else
      player:turnOver()
    end
    doSlash(player, event:getCostData(self).info)
  end,
})

-- 第 2 项
shensu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shensu.name) and player.phase == Player.Play and
      #player:getAvailableEquipSlots() > 0 and #kinds(player) > 0 and #targets(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local info = askSlash(player, "#tj009__shensu2")
    if info then
      event:setCostData(self, { info = info, tos = info.tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local slots = player:getAvailableEquipSlots()
    if #slots > 0 then
      local slot = room:askToChoice(player, {
        choices = slots,
        skill_name = shensu.name,
        prompt = "#tj009__shensu-slot",
      })
      room:abortPlayerArea(player, slot)
    end
    doSlash(player, event:getCostData(self).info)
    if not player.dead then
      room:setPlayerMark(player, "tj009__shensu_on-phase", 1)
    end
  end,
})

-- 保密的【杀】：先按普通【杀】结算到目标决定是否出【闪】之后，再公开种类（用户 2026-12-13 裁定「之后公开」）。
-- 多目标时每个目标分别保密（用户 2026-12-13 裁定，参照十周年谋司马懿〖平辽〗那种「对每名角色分别不公开」）：
-- 这次使用的牌（use.card）在结算过程中一直是普通【杀】，每个目标决定是否出【闪】之后，只把这一个目标的生效
-- （CardEffectData.card）换成真正的种类，所以后面的目标被问【闪】时仍不知道种类；
-- 这一次的生效（CardEffecting → on_effect）按火/雷/冰/毒【杀】造成伤害。整张牌结算完才把 use.card 换成真正的种类
-- （之后「本回合用过的种类」等记录按真正的种类算）。
---@param player ServerPlayer
---@param data CardEffectData
local function revealTo(player, data)
  local kind = data.extra_data.tj009__secret_kind
  data.tj009__revealed = true
  if kind ~= data.card.name then
    local card = Fk:cloneCard(kind)
    card.skillNames = table.simpleClone(data.card.skillNames)
    data.card = card
  end
  data.extra_data.tj009__shown = true
  player.room:sendLog{ type = "#tj009__shensu-reveal-to", from = player.id, to = { data.to.id }, arg = kind, toast = true }
end

local function pending(player, data)
  return data.from == player and data.use ~= nil and data.extra_data ~= nil and
    data.extra_data.tj009__secret_kind ~= nil and not data.tj009__revealed and data.to ~= nil
end

-- 目标没有出【闪】（或不能出）：进入「生效前」时对其公开，随后按真正的种类生效
shensu:addEffect(fk.BeforeCardEffect, {
  can_refresh = function(self, event, target, player, data)
    return pending(player, data)
  end,
  on_refresh = function(self, event, target, player, data)
    revealTo(player, data)
  end,
})

-- 目标出了【闪】抵消：也在此时对其公开
shensu:addEffect(fk.CardEffectCancelledOut, {
  can_refresh = function(self, event, target, player, data)
    return pending(player, data)
  end,
  on_refresh = function(self, event, target, player, data)
    revealTo(player, data)
  end,
})

-- 整张牌结算完：把这次使用的牌换成真正的种类；没有任何目标走到上面两个时机（被无效、目标死亡）时在此公开
shensu:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.tj009__secret_kind ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    local kind = data.extra_data.tj009__secret_kind
    local shown = data.extra_data.tj009__shown
    data.extra_data.tj009__secret_kind = nil
    data.extra_data.tj009__shown = nil
    if kind ~= data.card.name then
      data:changeCard(kind)
    end
    if not shown then
      player.room:sendLog{ type = "#tj009__shensu-reveal", from = player.id, arg = kind, toast = true }
    end
  end,
})

-- 限牌：记录本阶段已使用过的类别
shensu:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj009__shensu_on-phase") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getMark("@tj009__shensu-phase")
    mark = type(mark) == "table" and table.simpleClone(mark) or {}
    table.insertIfNeed(mark, data.card:getTypeString())
    room:setPlayerMark(player, "@tj009__shensu-phase", mark)
  end,
})

shensu:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if card and player:getMark("tj009__shensu_on-phase") > 0 then
      local mark = player:getMark("@tj009__shensu-phase")
      return type(mark) == "table" and table.contains(mark, card:getTypeString())
    end
  end,
})

-- AI：视为【杀】的收益要超过该项代价：①约两张摸牌（判定区有牌时为 0）；②废除装备栏 + 限牌（按手牌数）；③翻面（扣掉省下的弃牌）。
-- 种类随机（妙才要对手猜）；废除装备栏优先空着的（宝物 > 坐骑 > 武器 > 防具）。
local function shensuCost(ai, prompt)
  local player = ai.player
  prompt = prompt or ""
  if prompt:endsWith("1") then
    return #player:getCardIds("j") > 0 and 0 or 150
  elseif prompt:endsWith("2") then
    return 40 + 30 * player:getHandcardNum()
  end
  local excess = math.max(0, player:getHandcardNum() - player:getMaxCards())
  return -ai:getBenefitOfEvents(function(logic) logic:turnOver(player) end) - 40 * excess
end
shensu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    return U12.aiVirtualThink(self, ai, shensuCost(ai, ai.data[2]))
  end,
})
shensu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos, v = U12.aiBestVirtual(ai, { "slash" }, { bypass_distances = true, bypass_times = true }, self.skill_name)
    if not tos or #tos == 0 then return {}, 0 end
    tos = table.filter(tos, function(p) return table.contains(ai:getEnabledTargets(), p) end)
    if #tos > 0 and v > shensuCost(ai, ai.data[2]) then return tos, v end
    return {}, 0
  end,
})
local SLOT_ORDER = { "TreasureSlot", "OffensiveRideSlot", "DefensiveRideSlot", "WeaponSlot", "ArmorSlot" }
shensu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if (ai.data[6] or ""):startsWith("#tj009__shensu-slot") then
      local player = ai.player
      for _, empty in ipairs({ true, false }) do
        for _, s in ipairs(SLOT_ORDER) do
          if table.contains(choices, s) and
            (#player:getEquipments(Util.convertSubtypeAndEquipSlot(s)) == 0) == empty then
            return { s }, 1
          end
        end
      end
    end
    return { table.random(choices) }, 1
  end,
})

return shensu
