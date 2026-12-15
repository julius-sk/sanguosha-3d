-- General: 神华佗 (tj366__shenhuatuo) / Skill: 寰道
-- adapted from tenyear/pkg/tenyear_sp/skills/huandao.lua
local huandao = fk.CreateSkill {
  name = "tj366__huandao",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj366__huandao"] = "寰道",
  [":tj366__huandao"] = "限定技，出牌阶段，你可以选择一名其他角色复原武将牌，然后其可以获得其同名武将的一个技能，然后选择失去一个其他技能。",

  ["#tj366__huandao"] = "寰道：令一名角色复原武将牌并获得同名武将技能",
  ["#tj366__huandao-choose"] = "寰道：你可以获得技能“%arg”，然后选择另一项技能失去",
  ["#tj366__huandao-lose"] = "寰道：请选择你要失去的技能",

}

huandao:addEffect("active", {
  prompt = "#tj366__huandao",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(huandao.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local target = effect.tos[1]

    target:reset()
    if target.dead then return end
    local generals = Fk:getSameGenerals(target.general)
    local name = Fk.generals[target.general].trueName
    if name:startsWith("god") then
      table.insertTableIfNeed(generals, Fk:getSameGenerals(string.sub(name, 4)))
    else
      table.insertTableIfNeed(generals, Fk:getSameGenerals("god" .. name))
      local godGeneral = Fk.generals["god" .. name]
      if godGeneral and Fk:canUseGeneral(godGeneral.name) then
        table.insertIfNeed(generals, "god" .. name)
      end
    end

    if target.deputyGeneral and target.deputyGeneral ~= "" then
      table.insertTableIfNeed(generals, Fk:getSameGenerals(target.deputyGeneral))
      name = Fk.generals[target.deputyGeneral].trueName
      if name:startsWith("god") then
        table.insertTableIfNeed(generals, Fk:getSameGenerals(string.sub(name, 4)))
      else
        table.insertTableIfNeed(generals, Fk:getSameGenerals("god" .. name))
        local godGeneral = Fk.generals["god" .. name]
        if godGeneral and Fk:canUseGeneral(godGeneral.name) then
          table.insertIfNeed(generals, "god" .. name)
        end
      end
    end
    if #generals == 0 then return end

    local skill = room:tableRandomPick(Fk.generals[room:tableRandomPick(generals)]:getSkillNameList())
    local invoke = room:askToChoice(target, {
      choices = { skill, "Cancel" },
      skill_name = huandao.name,
      detailed = true,
      prompt = "#tj366__huandao-choose:::"..skill,
    })
    if invoke ~= "Cancel" then
      room:handleAddLoseSkills(target, skill)
      local choices = target:getSkillNameList()
      table.removeOne(choices, skill)
      if #choices > 0 then
        local choice = room:askToChoice(target, {
          choices = choices,
          skill_name = huandao.name,
          prompt = "#tj366__huandao-lose",
          detailed = true,
        })
        room:handleAddLoseSkills(target, "-"..choice)
      end
    end
  end,
})

-- AI: the limited 复原 is only worth it on a friend who is turned over (or chained at low hp). The target declines the
-- random same-name skill swap: trading a known skill for a random one is rarely better.
huandao:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) then
        local v = (not p.faceup and 300 or 0) + ((p.chained and p.hp <= 2) and 50 or 0)
        if v > best_v then best, best_v = p, v end
      end
    end
    if not best then return end
    return { {}, { best } }, best_v
  end,
})
huandao:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "Cancel") then return { "Cancel" }, 0 end
    return { choices[#choices] }, 0
  end,
})

return huandao
