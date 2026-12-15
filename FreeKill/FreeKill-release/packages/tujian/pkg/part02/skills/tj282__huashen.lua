-- General: 界左慈 (tj282__jiezuoci) / Skill: 化身 (tj282__huashen)
-- adapted from ol/pkg/ol_ex/skills/huashen.lua (FreeKill community package, GPL-3.0)
local huashen = fk.CreateSkill {
  name = "tj282__huashen",
}

Fk:loadTranslationTable {
  ["tj282__huashen"] = "化身",
  [":tj282__huashen"] = "游戏开始时，你随机获得四张未加入的武将牌作为“化身”，然后你声明其中一张“化身”上面的一个技能；你的性别与势力视为与“化身”相同，你永久拥有此技能。",

  ["@[private]&tj282__huashen"] = "化身",
  ["#tj282__huashen-skill"] = "化身：选择一张“化身”，再声明其上的一个技能，你获得此技能",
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

huashen:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huashen.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    addHuashen(player, drawHuashen(player, 4))
    declareHuashen(player, huashen.name, false, true)
  end,
})

return huashen
