-- General: 起许劭 (tj317__qixushao) / Skill: 评鉴
-- adapted from jsrg/pkg/beginning/skills/pingjian.lua
local pingjian = fk.CreateSkill {
  name = "tj317__pingjian",
}


Fk:loadTranslationTable{
  ["tj317__pingjian"] = "评鉴",
  [":tj317__pingjian"] = "你于“访客”的无类型标签或仅有锁定技标签的技能的发动时机可以发动该技能，然后你选择一项：1.移去该“访客”，然后摸一张牌；2.移去另一张“访客”。",

  ["#tj317__pingjian-choice"] = "评鉴：移除一张访客，若移除 %arg 则摸牌",

}

local function setFangke(player, is_start, is_death)
  local room = player.room
  local skills = {}
  for _, g in ipairs(player:getTableMark("@&tj317_fangke")) do
    local general = Fk.generals[g]
    for _, s in ipairs(general:getSkillNameList()) do
      local skill = Fk.skill_skels[s]
      if (#skill.tags == 0 or (#skill.tags == 1 and skill.tags[1] == Skill.Compulsory)) and
        not (player:hasSkill(s, true) and not player:isFakeSkill(Fk.skills[s])) then
        table.insertIfNeed(skills, s)
      end
    end
  end
  local fangke_skills = player:getTableMark("tj317_fangke_skills")
  if #fangke_skills > 0 then
    for _, skill in ipairs(fangke_skills) do
      if not table.contains(skills, skill) then
        player:loseFakeSkill(skill)
        Fk.skill_skels[skill]:onLose(player, is_death)
      end
    end
  end
  if #skills > 0 then
    for _, skill in ipairs(skills) do
      if not table.contains(fangke_skills, skill) then
        player:addFakeSkill(skill)
        player:prelightSkill(skill, true)
        Fk.skill_skels[skill]:onAcquire(player, is_start)
      end
    end
  end
  room:setPlayerMark(player, "tj317_fangke_skills", skills)
end

pingjian:addEffect(fk.AfterSkillEffect, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pingjian.name) and
      #player:getTableMark("@&tj317_fangke") > 0 and
      not data.skill.is_delay_effect and
      table.contains(player:getTableMark("tj317_fangke_skills"), data.skill:getSkeleton().name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = player:getMark("@&tj317_fangke")
    local owner = table.find(choices, function (name)
      local general = Fk.generals[name]
      return table.contains(general:getSkillNameList(), data.skill:getSkeleton().name)
    end) or "?"
    if #choices > 1 then
      -- plain choice box instead of the utility general chooser (no dependency on the utility package)
      choices = { room:askToChoice(player, {
        choices = table.simpleClone(choices),
        skill_name = pingjian.name,
        prompt = "#tj317__pingjian-choice:::"..owner,
      }) }
    end
    local choice = choices[1]
    room:removeTableMark(player, "@&tj317_fangke", choice)
    room:returnToGeneralPile({choice})
    setFangke(player)
    if choice == owner and not player.dead then
      player:drawCards(1, pingjian.name)
    end
  end,
})

pingjian:addEffect(fk.SkillEffect, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("tj317_fangke_skills"), data.skill:getSkeleton().name)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, s in ipairs(Fk.skills[data.skill:getSkeleton().name].related_skills) do
      if s:isInstanceOf(StatusSkill) then
        room:addSkill(s)
      end
    end
  end,
})

pingjian:addAcquireEffect(function (self, player, is_start)
  setFangke(player, is_start, false)
end)
pingjian:addLoseEffect(function (self, player, is_death)
  setFangke(player, false, is_death)
end)

pingjian:addEffect(fk.EventAcquireSkill, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("tj317_fangke_skills"), data.skill.name)
  end,
  on_refresh = function (self, event, target, player, data)
    setFangke(player)
  end,
})

pingjian:addEffect(fk.EventLoseSkill, {
  can_refresh = function (self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("tj317_fangke_skills"), data.skill.name)
  end,
  on_refresh = function (self, event, target, player, data)
    setFangke(player)
  end,
})

pingjian:addEffect("invalidity", {
  recheck_invalidity = true,
  invalidity_func = function (self, from, skill)
    return not from:hasSkill(pingjian.name) and from:getMark("tj317_fangke_skills") ~= 0 and
      table.contains(from:getTableMark("tj317_fangke_skills"), skill.name)
  end,
})

-- AI: 移去刚发动技能的那张“访客”并摸一张（回合开始会补满四张）
pingjian:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local owner = (ai.data[6] or ""):split(":")[4]
    if owner and table.contains(choices, owner) then return { owner }, 1 end
    return { choices[1] }, 0
  end,
})

return pingjian
