-- General: 神典韦 (tj367__shendianwei) / Skill: 絜挟
-- adapted from tenyear/pkg/tenyear_sp/skills/qiexie.lua
-- NOTE: the reference uses two token equip cards (左膀/右臂) from tenyear_token. This package cannot ship
-- cards from a skill file, so the chosen generals are kept as a general-list mark that occupies weapon
-- slots logically: they grant attack range and skills, but are not real equip cards.
local jiexie = fk.CreateSkill {
  name = "tj367__jiexie",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj367__jiexie"] = "絜挟",
  [":tj367__jiexie"] = "锁定技，准备阶段，你在剩余武将牌堆中随机观看五张武将牌，然后选择其中任意张当武器牌置于你的装备区内，此类武器牌拥有以下规则：1.无花色点数且攻击范围为此牌体力上限；2.武器效果为牌上描述中含有“【杀】”的无标签或仅有锁定技标签的技能；3.此牌离开你的装备区时你令其销毁。",

  ["#tj367__jiexie-choose"] = "絜挟：选择至多%arg张武将牌当武器牌置入装备区",
  ["@&tj367__jiexie"] = "絜挟",
}

local function armSkills(generalName)
  local ret = {}
  for _, skillName in ipairs(Fk.generals[generalName]:getSkillNameList()) do
    local skel = Fk.skill_skels[skillName]
    if skel and string.find(Fk:translate(":" .. skillName, "zh_CN"), "【杀】", 1, true) and
      (#skel.tags == 0 or (#skel.tags == 1 and skel.tags[1] == Skill.Compulsory)) then
      table.insert(ret, skillName)
    end
  end
  return ret
end

local function freeWeaponSlots(player)
  return #player:getAvailableEquipSlots(Card.SubtypeWeapon) - #player:getEquipments(Card.SubtypeWeapon) -
    #player:getTableMark("@&tj367__jiexie")
end

jiexie:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiexie.name) and player.phase == Player.Start and
      freeWeaponSlots(player) > 0 and #player.room.general_pile > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local generals = table.filter(room.general_pile, function(g)
      return Fk.generals[g] ~= nil
    end)
    if #generals == 0 then return end
    generals = room:tableRandomPick(generals, math.min(5, #generals))
    local n = math.min(freeWeaponSlots(player), #generals)
    local chosen = room:askToChoices(player, {
      choices = generals,
      min_num = 0,
      max_num = n,
      skill_name = jiexie.name,
      prompt = "#tj367__jiexie-choose:::"..n,
      cancelable = true,
    })
    if type(chosen) ~= "table" or #chosen == 0 then return end
    local skills = {}
    for _, g in ipairs(chosen) do
      room:findGeneral(g)
      room:addTableMark(player, "@&tj367__jiexie", g)
      for _, s in ipairs(armSkills(g)) do
        if not player:hasSkill(s, true) then
          table.insertIfNeed(skills, s)
        end
      end
    end
    if #skills > 0 then
      local mark = player:getTableMark("tj367__jiexie_skills")
      table.insertTableIfNeed(mark, skills)
      room:setPlayerMark(player, "tj367__jiexie_skills", mark)
      room:handleAddLoseSkills(player, table.concat(skills, "|"), nil, true, false)
    end
  end,
})

jiexie:addEffect("atkrange", {
  virtual_weapon_func = function(self, player)
    local n
    for _, g in ipairs(player:getTableMark("@&tj367__jiexie")) do
      local general = Fk.generals[g]
      if general then
        n = math.max(n or 0, general.maxHp)
      end
    end
    return n
  end,
})

-- AI: fill every free slot, preferring generals with 【杀】 skills, then higher max HP (attack range)
jiexie:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = table.filter(ai.data[1], function(g) return Fk.generals[g] ~= nil end)
    local max = (ai.data[3] or {})[2] or 1
    local score = {}
    for _, g in ipairs(choices) do
      score[g] = #armSkills(g) * 10 + Fk.generals[g].maxHp
    end
    table.sort(choices, function(a, b) return score[a] > score[b] end)
    return table.slice(choices, 1, max + 1), 1
  end,
})

jiexie:addLoseEffect(function (self, player, is_death)
  local room = player.room
  local skills = player:getTableMark("tj367__jiexie_skills")
  for _, g in ipairs(player:getTableMark("@&tj367__jiexie")) do
    room:returnToGeneralPile({g})
  end
  room:setPlayerMark(player, "@&tj367__jiexie", 0)
  room:setPlayerMark(player, "tj367__jiexie_skills", 0)
  if #skills > 0 then
    room:handleAddLoseSkills(player, "-" .. table.concat(skills, "|-"), nil, true, false)
  end
end)

return jiexie
