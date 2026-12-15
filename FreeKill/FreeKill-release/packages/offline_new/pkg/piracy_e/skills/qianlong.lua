
local qianlong = fk.CreateSkill {
  name = "ofl__qianlong",
  tags = { Skill.Permanent },
  related_skills = { "juejin", "ofl__wuhui" }
}

Fk:loadTranslationTable{
  ["ofl__qianlong"] = "潜龙",
  [":ofl__qianlong"] = "持恒技，游戏开始时，你随机获得五张魏势力曹姓武将牌并选择任意五个技能获得；每轮结束时，你失去一个以此法获得的技能。"..
  "当你失去所有这些技能时或首次进入濒死状态，你回复所有体力并于本回合结束后执行一个额外回合，获得〖决进〗和〖无回〗。",

  ["#ofl__qianlong-choice"] = "潜龙：获得其中五个技能",
  ["#ofl__qianlong-lose"] = "潜龙：失去一个技能",

  ["#ofl__qianlong1"] = "待得惊雷起，腾云越井时！",
  ["#ofl__qianlong2"] = "金鳞暗晦，隐愈其身！",
  ["#ofl__qianlong3"] = "藏牙伏爪甲，嗟我亦同然。",
  ["#ofl__qianlong4"] = "身困犹威烈，鳅鳝何敢前！",
  ["#ofl__qianlong5"] = "伤哉龙受困，不能越深渊。",
  ["#ofl__qianlong6"] = "虽陷方寸境，一跃天地宽！",
}

local U = require "packages.utility.utility"

qianlong:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qianlong.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local generals = table.filter(room.general_pile, function (name)
      local general_name = Fk:translate(name, "zh_CN")
      if (general_name[1] == "曹" or (general_name:len() > 1 and general_name[2] == "曹")) and name ~= "ofl__caomao" then
        local general = Fk.generals[name]
        return general.kingdom == "wei" or general.subkingdom == "wei"
      end
    end)
    if #generals == 0 then return end
    local n = 5
    if player:hasSkill("ofl__weitong") and
      table.find(room:getOtherPlayers(player), function (p)
        return p.kingdom == "wei"
      end) then
      n = 8
    end
    generals = room:tableRandomPick(generals, n)
    for _, g in ipairs(generals) do
      table.removeOne(room.general_pile, g)
    end
    local skill, general = {}, {}
    for _, g in ipairs(generals) do
      local skills = Fk.generals[g]:getSkillNameList(player.role == "lord")
      for _, s in ipairs(skills) do
        if table.insertIfNeed(skill, s) then
          table.insert(general, g)
        end
      end
    end
    local skills = U.askToChooseSkills(player, {
      skill_name = qianlong.name,
      prompt = "#ofl__qianlong-choice",
      min_num = 5,
      max_num = 5,
      skills = skill,
      generals = general,
    })
    room:setPlayerMark(player, qianlong.name, skills)
    room:handleAddLoseSkills(player, skills)
  end,
})

qianlong:addEffect(fk.RoundEnd, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(qianlong.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local skills = table.filter(player:getTableMark(qianlong.name), function (s)
      return player:hasSkill(s, true)
    end)
    if #skills > 0 then
      local skill = U.askToChooseSkills(player, {
        skill_name = qianlong.name,
        prompt = "#ofl__qianlong-lose",
        min_num = 1,
        max_num = 1,
        skills = skills,
      })[1]
      room:handleAddLoseSkills(player, "-"..skill)
    end
  end,
})

local spec = {
  on_use = function (self, event, target, player, data)
    local room = player.room
    if player:isWounded() then
      room:recover{
        who = player,
        num = player.maxHp - player.hp,
        recoverBy = player,
        skillName = qianlong.name,
      }
      if player.dead then return end
    end
    player:gainAnExtraTurn(true, qianlong.name)
    room:handleAddLoseSkills(player, "juejin|ofl__wuhui")
  end,
}

qianlong:addEffect(fk.EventLoseSkill, {
  anim_type = "big",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qianlong.name) and
      not table.find(player:getTableMark(qianlong.name), function (s)
        return player:hasSkill(s, true)
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

qianlong:addEffect(fk.EnterDying, {
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qianlong.name) and
      player:usedEffectTimes(self.name, Player.HistoryGame) == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

return qianlong
