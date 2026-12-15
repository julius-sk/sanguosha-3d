local tuanlian = fk.CreateSkill {
  name = "horse__tuanlian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["horse__tuanlian"] = "团练",
  [":horse__tuanlian"] = "锁定技，游戏开始时，你随机获得五张姓名或称号带有“马”的武将牌，称为“赛马”；"..
  "当你每回合首次造成或受到伤害后，随机获得一张“赛马”。",

  ["@&horse__tuanlian"] = "赛马",
}

local function gainHorse(player, n)
  local room = player.room
  local generals = table.filter(room.general_pile, function (g)
    return string.find(Fk:translate(g, "zh_CN"), "马") ~= nil or string.find(Fk:translate("#"..g, "zh_CN"), "马") ~= nil
  end)
  if #generals > 0 then
    generals = room:tableRandomPick(generals, n)
    for _, g in ipairs(generals) do
      room:findGeneral(g)
      room:addTableMark(player, "@&horse__tuanlian", g)
    end
  end
  local skills = {}
  for _, g in ipairs(player:getTableMark("@&horse__tuanlian")) do
    local general = Fk.generals[g]
    if #general:getSkillNameList() > 0 then
      local skill = Fk.skill_skels[general:getSkillNameList()[1]]
      if not (player:hasSkill(skill.name, true) and not player:isFakeSkill(Fk.skills[skill.name])) then
        table.insertIfNeed(skills, skill.name)
      end
    end
  end
  local fangke_skills = player:getTableMark("horse__jingji_skills")
  if #fangke_skills > 0 then
    for _, skill in ipairs(fangke_skills) do
      if not table.contains(skills, skill) then
        player:loseFakeSkill(skill)
        Fk.skill_skels[skill]:onLose(player, false)
      end
    end
  end
  if #skills > 0 then
    for _, skill in ipairs(skills) do
      if not table.contains(fangke_skills, skill) then
        player:addFakeSkill(skill)
        player:prelightSkill(skill, true)
        Fk.skill_skels[skill]:onAcquire(player, false)
      end
    end
  end
  room:setPlayerMark(player, "horse__jingji_skills", skills)
end

tuanlian:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tuanlian.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    gainHorse(player, 5)
  end,
})

tuanlian:addEffect(fk.Damage, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tuanlian.name) then
      local damage_events = player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player
      end, Player.HistoryTurn)
      return #damage_events > 0 and damage_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    gainHorse(player, 1)
  end,
})

tuanlian:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tuanlian.name) then
      local damage_events = player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.to == player
      end, Player.HistoryTurn)
      return #damage_events > 0 and damage_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    gainHorse(player, 1)
  end,
})

return tuanlian
