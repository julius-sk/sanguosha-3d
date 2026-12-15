-- General: 族荀采 (tj342__zuxuncai) / Skill: 烈誓 (tj342__lieshi)
-- adapted from ol/pkg/menfa/skills/lieshi.lua (FreeKill community packages, GPL-3.0)
-- 读法（见 status.json notes）：
-- * 发动时先废除自己一个装备栏（没有未废除的装备栏就不能发动），出牌阶段不限次数。
-- * 你选一项执行，然后选一名其他角色执行“后一项”（循环：①→②→③→①）。
-- * 〖还阴〗①“倒置”后，选项顺序变为 ③②①，“后一项”随之变为原来的“前一项”（①→③→②→①）。
-- * “弃置所有【闪】/【杀】”只弃手牌（同官方〖烈誓〗）；①即使判定区已废除也可以选（仍受到伤害）。
local lieshi = fk.CreateSkill{
  name = "tj342__lieshi",
}

Fk:loadTranslationTable{
  ["tj342__lieshi"] = "烈誓",
  [":tj342__lieshi"] = "出牌阶段，你可以废除一个装备栏并选择执行一项下面的循环选项：①受到1点无来源的火焰伤害并废除判定区；②弃置所有【闪】；③弃置所有【杀】。然后令一名其他角色执行后一项。",

  ["#tj342__lieshi"] = "烈誓：废除一个装备栏并执行一项，然后令一名其他角色执行后一项",
  ["#tj342__lieshi-slot"] = "烈誓：选择要废除的装备栏",
  ["#tj342__lieshi-choose"] = "烈誓：选择一名其他角色，令其执行“%arg”",
  ["tj342__lieshi1"] = "①受到1点无来源火焰伤害并废除判定区",
  ["tj342__lieshi2"] = "②弃置所有【闪】",
  ["tj342__lieshi3"] = "③弃置所有【杀】",
}

local OPTS = { "tj342__lieshi1", "tj342__lieshi2", "tj342__lieshi3" }

--- 循环中的“后一项”；倒置后方向相反
local function nextOf(player, i)
  if player:getMark("@@tj342__haiyin_reversed") > 0 then
    return (i + 1) % 3 + 1 -- 1→3, 2→1, 3→2
  end
  return i % 3 + 1 -- 1→2, 2→3, 3→1
end

---@param room Room
---@param p ServerPlayer
---@param i integer
local function doOption(room, p, i)
  if p.dead then return end
  if i == 1 then
    room:damage{ to = p, damage = 1, damageType = fk.FireDamage, skillName = lieshi.name }
    if not p.dead and not p:isJudgeAreaSealed() then
      room:abortPlayerArea(p, Player.JudgeSlot)
    end
  else
    local name = i == 2 and "jink" or "slash"
    local ids = table.filter(p:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == name and not p:prohibitDiscard(id)
    end)
    if #ids > 0 then
      room:throwCard(ids, lieshi.name, p, p)
    end
  end
end

lieshi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj342__lieshi",
  interaction = function(self, player)
    return UI.ComboBox { choices = OPTS, all_choices = OPTS }
  end,
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return #player:getAvailableEquipSlots() > 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local i = table.indexOf(OPTS, self.interaction.data)
    if i < 1 then i = 1 end
    local slots = player:getAvailableEquipSlots()
    if #slots == 0 then return end
    local slot = slots[1]
    if #slots > 1 then
      slot = room:askToChoice(player, { choices = slots, skill_name = lieshi.name, prompt = "#tj342__lieshi-slot" })
    end
    room:abortPlayerArea(player, slot)
    doOption(room, player, i)
    if player.dead then return end
    local others = room:getOtherPlayers(player, false)
    if #others == 0 then return end
    local j = nextOf(player, i)
    local to = room:askToChoosePlayers(player, {
      targets = others, min_num = 1, max_num = 1,
      skill_name = lieshi.name, prompt = "#tj342__lieshi-choose:::" .. OPTS[j], cancelable = false,
    })[1] or others[1]
    doOption(room, to, j)
  end,
})

-- AI：只在有空着的装备栏时发动，且只选「下一项是火焰伤害」的那一项（正常为③弃【杀】，倒置后为②弃【闪】），
-- 自己要弃的那种牌不多于 1 张；火焰伤害给收益最高的敌人，弃牌项给手牌最多的敌人；废除装备栏优先空栏。
local U12 = require "packages.tujian.pkg.part12.p12_util"
local SLOT_ORDER = { "TreasureSlot", "OffensiveRideSlot", "DefensiveRideSlot", "WeaponSlot", "ArmorSlot" }
local function emptySlot(player, slots)
  for _, s in ipairs(SLOT_ORDER) do
    if table.contains(slots, s) and #player:getEquipments(Util.convertSubtypeAndEquipSlot(s)) == 0 then return s end
  end
end
lieshi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local fw, r, v = U12.aiForward(self, ai)
    if fw then return r, v end
    local player = ai.player
    if not emptySlot(player, player:getAvailableEquipSlots()) then return end
    local i = player:getMark("@@tj342__haiyin_reversed") > 0 and 2 or 3
    local name = i == 2 and "jink" or "slash"
    local n = #table.filter(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == name end)
    if n > 1 then return end
    local best = 0
    for _, p in ipairs(player.room:getOtherPlayers(player, false)) do
      local val = ai:getBenefitOfEvents(function(logic)
        logic:damage { to = p, damage = 1, damageType = fk.FireDamage, skillName = self.skill_name }
      end)
      best = math.max(best, val)
    end
    if best <= 0 then return end
    return { {}, {}, OPTS[i] }, best - 40 - 60 * n
  end,
})
lieshi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    return { emptySlot(ai.player, choices) or choices[#choices] }, 1
  end,
})
lieshi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = ai:getEnabledTargets()
    local fire = (ai.data[2] or ""):endsWith("lieshi1")
    local best, bv = nil, -math.huge
    for _, p in ipairs(tos) do
      local v
      if fire then
        v = ai:getBenefitOfEvents(function(logic)
          logic:damage { to = p, damage = 1, damageType = fk.FireDamage, skillName = self.skill_name }
        end)
      else
        v = (ai:isEnemy(p) and 1 or -1) * p:getHandcardNum()
      end
      if v > bv then best, bv = p, v end
    end
    return { best or tos[1] }, 1
  end,
})

return lieshi
