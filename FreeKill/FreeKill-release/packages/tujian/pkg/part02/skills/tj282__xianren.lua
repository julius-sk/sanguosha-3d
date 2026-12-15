-- General: 界左慈 (tj282__jiezuoci) / Skill: 仙人 (tj282__xianren)
-- original (huashen helpers after ol/pkg/ol_ex/skills/huashen.lua, GPL-3.0)
local xianren = fk.CreateSkill {
  name = "tj282__xianren",
}

Fk:loadTranslationTable {
  ["tj282__xianren"] = "仙人",
  [":tj282__xianren"] = "你的回合开始时，你可以减少一点体力上限再声明并获得你其中一张“化身”的一个普通技能。出牌阶段限一次，你可以将一张未声明”化身”当仅能指定该势力为目标的一张即时牌使用。",

  ["#tj282__xianren"] = "仙人：将一张未声明的“化身”当一张即时牌使用（仅能指定该“化身”势力的角色为目标）",
  ["#tj282__xianren-invoke"] = "仙人：你可以减1点体力上限，声明并获得一张“化身”的一个普通技能",
  ["#tj282__xianren-general"] = "仙人：选择一张未声明的“化身”",
  ["#tj282__xianren-use"] = "仙人：将“化身”%arg当一张即时牌使用（仅能指定%arg2势力角色为目标）",
}

local U = require("packages.utility.utility")

-- "化身" generals live in the private mark "@[private]&tj282__huashen" (list of general names).
-- Hidden mark "tj282__huashen_declared": names of the huashen a skill has been declared from.
local HUASHEN = "&tj282__huashen"

---@param player ServerPlayer
---@param n integer
---@return string[] @ the generals drawn from the general pile (not yet added)
local function drawHuashen(player, n)
  local room = player.room
  local generals = table.filter(room.general_pile, function (name)
    return Fk.generals[name] ~= nil and #Fk.generals[name]:getSkillNameList() > 0
  end)
  local ret = {}
  for _ = 1, n do
    if #generals == 0 then break end
    local g = table.remove(generals, math.random(#generals))
    table.insert(ret, g)
    table.removeOne(room.general_pile, g)
  end
  return ret
end

---@param player ServerPlayer
---@param names string[]
local function addHuashen(player, names)
  local mark = U.getPrivateMark(player, HUASHEN)
  table.insertTable(mark, names)
  U.setPrivateMark(player, HUASHEN, mark)
end


--- Declare one skill of one huashen and gain it permanently.
---@param player ServerPlayer
---@param skill_name string
---@param normal_only boolean @ only "普通技能" (no lord / limited / wake / switch / quest / kingdom skills)
---@param change_property boolean @ gender and kingdom become those of the huashen
---@return boolean
local function declareHuashen(player, skill_name, normal_only, change_property)
  local room = player.room
  local generals = U.getPrivateMark(player, HUASHEN)
  if #generals == 0 then return false end
  local tags = { Skill.Lord, Skill.Limited, Skill.Wake, Skill.Switch, Skill.Quest, Skill.AttachedKingdom }
  local choice_generals, skillList = {}, {}
  for _, g in ipairs(generals) do
    local skills = {}
    for _, s in ipairs(Fk.generals[g]:getSkillNameList()) do
      local sk = Fk.skills[s]
      if sk and not player:hasSkill(s, true) and
        not (normal_only and table.find(tags, function (tag) return sk:hasTag(tag) end)) then
        table.insert(skills, s)
      end
    end
    if #skills > 0 then
      table.insert(choice_generals, g)
      table.insert(skillList, skills)
    end
  end
  if #choice_generals == 0 then return false end
  local result = U.askToChooseGeneralSkills(player, {
    skill_name = skill_name,
    generals = choice_generals,
    skills = skillList,
    min_num = 1,
    max_num = 1,
    prompt = "#tj282__huashen-skill",
    cancelable = false,
  })
  local skill = type(result) == "table" and result[1] or nil
  if not skill then
    skill = skillList[1][1]
  end
  local generalName = choice_generals[1]
  for i, s in ipairs(skillList) do
    if table.contains(s, skill) then
      generalName = choice_generals[i]
      break
    end
  end
  room:addTableMarkIfNeed(player, "tj282__huashen_declared", generalName)
  if change_property then
    local general = Fk.generals[generalName]
    if player.gender ~= general.gender then
      room:changeGender(player, general.gender)
    end
    if player.kingdom ~= general.kingdom then
      room:changeKingdom(player, general.kingdom, true)
    end
  end
  room:handleAddLoseSkills(player, skill)
  return true
end

xianren:addEffect("active", {
  anim_type = "special",
  prompt = "#tj282__xianren",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    if player:usedSkillTimes(xianren.name, Player.HistoryPhase) > 0 then return false end
    local declared = player:getTableMark("tj282__huashen_declared")
    return table.find(U.getPrivateMark(player, HUASHEN), function (g)
      return not table.contains(declared, g)
    end) ~= nil
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local declared = player:getTableMark("tj282__huashen_declared")
    local generals = table.filter(U.getPrivateMark(player, HUASHEN), function (g)
      return not table.contains(declared, g)
    end)
    if #generals == 0 then return end
    local g = room:askToChoice(player, {
      choices = generals,
      skill_name = xianren.name,
      prompt = "#tj282__xianren-general",
    })
    if not table.contains(generals, g) then g = generals[1] end
    local kingdom = Fk.generals[g].kingdom
    local targets = table.filter(room.alive_players, function (p)
      return p.kingdom == kingdom
    end)
    if #targets == 0 then return end
    local use = room:askToUseVirtualCard(player, {
      name = Fk:getAllCardNames("bt"),
      skill_name = xianren.name,
      prompt = "#tj282__xianren-use:::"..g..":"..kingdom,
      cancelable = true,
      extra_data = {
        bypass_times = false,
        extraUse = false,
        exclusive_targets = table.map(targets, Util.IdMapper),
      },
      skip = true,
    })
    if not use then return end
    -- only targets of that kingdom
    use.tos = table.filter(use.tos, function (p)
      return p.kingdom == kingdom
    end)
    if #use.tos == 0 then return end
    local mark = U.getPrivateMark(player, HUASHEN)
    table.removeOne(mark, g)
    U.setPrivateMark(player, HUASHEN, mark)
    room:returnToGeneralPile({ g })
    room:useCard(use)
  end,
})

xianren:addEffect(fk.TurnStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xianren.name) and
      #U.getPrivateMark(player, HUASHEN) > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xianren.name,
      prompt = "#tj282__xianren-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if player.dead then return end
    declareHuashen(player, xianren.name, true, false)
  end,
})

-- AI:
-- 回合开始：受伤时（减上限不掉体力）或体力上限 ≥ 4 时才减上限换技能
-- 出牌阶段：有一张未声明“化身”的势力里有敌人时发动，选敌人最多的那张，当【杀】/拆/顺/决斗/火攻等对敌人使用
local xianren_names = { "snatch", "dismantlement", "duel", "fire__slash", "thunder__slash", "slash", "fire_attack" }
local function xianrenGenerals(ai)
  local declared = ai.player:getTableMark("tj282__huashen_declared")
  return table.filter(U.getPrivateMark(ai.player, HUASHEN), function(g)
    return not table.contains(declared, g)
  end)
end
local function xianrenEnemyCount(ai, g)
  local k = Fk.generals[g] and Fk.generals[g].kingdom
  return #table.filter(ai.room.alive_players, function(p) return p.kingdom == k and ai:isEnemy(p) end)
end
xianren:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    return player.maxHp >= 4 or (player.maxHp >= 3 and player:isWounded())
  end,
})
xianren:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local best, n = choices[1], -1
    for _, g in ipairs(choices) do
      if Fk.generals[g] then
        local c = xianrenEnemyCount(ai, g)
        if c > n then best, n = g, c end
      end
    end
    return { best }, 1
  end,
})
xianren:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "virtual_viewas" then
      local allowed = (ai.data[4] or {}).choices or {}
      local best, best_val = nil, 0
      for _, name in ipairs(xianren_names) do
        if table.contains(allowed, name) then
          -- 不能用 handler:update 切换 virtual_viewas 的牌名（它的弹窗是 ToBeDecided，传字符串会报错），手算目标
          local card = Fk:cloneCard(name)
          card.skillName = self.skill_name
          local ex = (ai.data[4] or {}).exclusive_targets
          for _, p in ipairs(ai.room.alive_players) do
            if ai:isEnemy(p) and (not ex or table.contains(ex, p.id)) and ai.player:canUseTo(card, p) then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = ai.player, tos = { p }, card = card }
              end)
              if v > best_val then best, best_val = { {}, { p }, name }, v end
            end
          end
        end
      end
      return best, best_val
    elseif ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    for _, g in ipairs(xianrenGenerals(ai)) do
      if xianrenEnemyCount(ai, g) > 0 then return { {}, {} }, 30 end
    end
  end,
})

return xianren
