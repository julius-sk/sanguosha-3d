
local huashen = fk.CreateSkill {
  name = "wzzz__huashen",
}

Fk:loadTranslationTable {
  ["wzzz__huashen"] = "化身",
  [":wzzz__huashen"] = "游戏开始时，你将三张未加入游戏的武将牌扣置于此武将牌一侧，称为“化身”，然后亮出其中一张并声明此“化身”的一个技能" ..
  "（主公技、限定技、觉醒技除外），你视为拥有该技能；回合开始时或结束时，你可以更改亮出的“化身”和声明的技能；"..
  "你的性别和势力视为与亮出的“化身”相同。",

  ["@[private]&wzzz__huashen"] = "化身",
  ["@wzzz__huashen_skill"] = "化身",
  ["#wzzz__huashen-skill"] = "化身：选择一个武将，再选择一个要获得的技能",

  ["$wzzz__huashen1"] = "百鬼众魅，自缚见形。",
  ["$wzzz__huashen2"] = "来去无踪，众谓诡异。",
}

local U = require("packages.utility.utility")

local huashen_blacklist = {
  -- imba
  "zuoci", "ol_ex__zuoci", "qyt__dianwei", "starsp__xiahoudun",
  -- haven't available skill
  "js__huangzhong", "olz__wangyun",
}

local function Gethuashen(player, n)
  local room = player.room
  local generals = table.filter(room.general_pile, function(name)
    return not table.contains(huashen_blacklist, name)
  end)
  local mark = U.getPrivateMark(player, "&wzzz__huashen")
  for _ = 1, n do
    if #generals == 0 then break end
    local g = table.remove(generals, math.random(#generals))
    table.insert(mark, g)
    table.removeOne(room.general_pile, g)
  end
  U.setPrivateMark(player, "&wzzz__huashen", mark)
end

local function Dohuashen(player)
  local room = player.room
  local generals = U.getPrivateMark(player, "&wzzz__huashen")
  if #generals == 0 then return end
  local default = {}
  local skillList = {}
  for _, g in ipairs(generals) do
    local general = Fk.generals[g]
    local skills = {}
    local tags = { Skill.Lord, Skill.Limited, Skill.Wake }
    for _, skillName in ipairs(general:getSkillNameList()) do
      local s = Fk.skills[skillName]
      if table.every(tags, function(tag)
            return not s:hasTag(tag)
          end) then
        table.insert(skills, skillName)
        if #default == 0 then
          default = { g, skillName }
        end
      end
    end
    table.insert(skillList, skills)
  end
  local result = U.askToChooseGeneralSkills(player, {
    skill_name = huashen.name,
    generals = generals,
    skills = skillList,
    min_num = 1,
    max_num = 1,
    prompt = "#wzzz__huashen-skill",
    cancelable = false,
  })
  local skill = result[1]
  if not skill then return end
  local generalName = "diaochan"
  for i, s in ipairs(skillList) do
    if table.contains(s, skill) then
      generalName = generals[i]
      break
    end
  end
  local general = Fk.generals[generalName]
  room:setPlayerMark(player, "wzzz__huashen_general", generalName)
  if player:getMark("HuashenOrignalProperty") == 0 then
    room:setPlayerMark(player, "HuashenOrignalProperty", { player.gender, player.kingdom })
  end
  player.gender = general.gender
  room:broadcastProperty(player, "gender")
  player.kingdom = general.kingdom
  room:askToChooseKingdom({ player })
  room:broadcastProperty(player, "kingdom")
  local old_mark = player:getMark("@wzzz__huashen_skill")
  if old_mark ~= 0 then
    room:handleAddLoseSkills(player, "-" .. old_mark[2])
  end
  room:setPlayerMark(player, "@wzzz__huashen_skill", { generalName, skill })
  room:handleAddLoseSkills(player, skill)
  room:delay(500)
end

huashen:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huashen.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    Gethuashen(player, 3)
    Dohuashen(player)
  end,
})

local spec = {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huashen.name) and
      #U.getPrivateMark(player, "&wzzz__huashen") > 0
  end,
  on_use = function(self, event, target, player, data)
    Dohuashen(player)
  end,
}
huashen:addEffect(fk.TurnStart, spec)
huashen:addEffect(fk.TurnEnd, spec)

huashen:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "@[private]&wzzz__huashen", 0)
  local pro = player:getMark("HuashenOrignalProperty")
  if pro ~= 0 then
    player.gender = pro[1]
    room:broadcastProperty(player, "gender")
    player.kingdom = pro[2]
    room:broadcastProperty(player, "kingdom")
    room:setPlayerMark(player, "HuashenOrignalProperty", 0)
  end
end)

return huashen
