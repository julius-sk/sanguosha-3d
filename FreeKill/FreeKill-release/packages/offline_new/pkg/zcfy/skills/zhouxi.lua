
local zhouxi = fk.CreateSkill{
  name = "sxfy__zhouxi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["sxfy__zhouxi"] = "骤袭",
  [":sxfy__zhouxi"] = "锁定技，准备阶段，你在剩余武将牌堆中随机观看三张武将牌，然后获得其中一个技能描述中含有“伤害”的技能，直到你下回合开始。",

  ["#sxfy__zhouxi-choice"] = "骤袭：获得一个“伤害”技能直到下回合开始",
}

local U = require "packages.utility.utility"

zhouxi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zhouxi.name) and player.phase == Player.Start
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local generals = room:tableRandomPick(room.general_pile, 3)
    local disable_generals = {}
    for _, g in ipairs(generals) do
      local yes = false
      for _, skill in ipairs(Fk.generals[g]:getSkillNameList(player.role == "lord" and player.role_shown)) do
        if string.find(Fk:translate(":"..skill, "zh_CN"), "伤害") then
          yes = true
          break
        end
      end
      if not yes then
        table.insert(disable_generals, g)
      end
    end
    generals = U.askToChooseGeneralsAndChoice(player, {
      generals = generals,
      skill_name = zhouxi.name,
      min_num = #disable_generals < #generals and 1 or 0,
      max_num = #disable_generals < #generals and 1 or 0,
      prompt = "#sxfy__zhouxi-choice",
      disable_generals = disable_generals,
    })
    if #generals == 0 then return end
    local skills = {}
    for _, skill in ipairs(Fk.generals[generals[1]]:getSkillNameList(player.role == "lord" and player.role_shown)) do
      if string.find(Fk:translate(":"..skill, "zh_CN"), "伤害") then
        table.insert(skills, skill)
      end
    end
    local choice = room:askToChoice(player, {
      choices = skills,
      skill_name = zhouxi.name,
      prompt = "#sxfy__zhouxi-choice",
      detailed = true,
    })
    room:addTableMark(player, zhouxi.name, choice)
    room:handleAddLoseSkills(player, choice)
  end,
})

zhouxi:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark(zhouxi.name) ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local skills = player:getMark(zhouxi.name)
    room:setPlayerMark(player, zhouxi.name, 0)
    room:handleAddLoseSkills(player, "-"..table.concat(skills, "|-"))
  end,
})

return zhouxi
