-- General: 夏侯霸 (tj140__xiahouba) / Skill: 豹变
-- original（结构参考 sp/pkg/sp/skills/baobian.lua 的「获得技能」写法）
-- 判断（待用户确认）：
--   * 「每造成或受到伤害后」按每次伤害事件触发一次（不按点数）；锁定获得，获得哪个由夏侯霸自己选；
--   * 四个技能都获得过以后，这一句不再有效果（失去过的也算获得过，不能再次获得）；
--   * 濒死时「失去若干个以上技能并回复至等量体力」：选择失去至少一个当前拥有的这四个技能，体力回复至失去的个数。
local baobian = fk.CreateSkill {
  name = "tj140__baobian",
  related_skills = { "tj140__tiaoxin", "tj140__paoxiao", "tj140__shensu", "tj140__jingce" },
}

Fk:loadTranslationTable{
  ["tj140__baobian"] = "豹变",
  [":tj140__baobian"] = "当你每造成或受到伤害后，从下面技能中获得一个未获得过的技能：“挑衅”、“咆哮”、“神速”、“精策”。当你受到非【杀】造成的伤害后，你可以摸一张牌。当你进入濒死时，你可以失去若干个以上技能并回复至等量体力。",

  ["#tj140__baobian-gain"] = "豹变：选择获得一个技能",
  ["#tj140__baobian-draw"] = "豹变：你可以摸一张牌",
  ["#tj140__baobian-dying"] = "豹变：你可以失去任意个以上技能，体力回复至失去的技能数",
}

local POOL = { "tj140__tiaoxin", "tj140__paoxiao", "tj140__shensu", "tj140__jingce" }
local GOT = "tj140__baobian_got"

local gainSpec = {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baobian.name) and
      table.find(POOL, function(s) return not table.contains(player:getTableMark(GOT), s) end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = table.filter(POOL, function(s) return not table.contains(player:getTableMark(GOT), s) end)
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = POOL,
      skill_name = baobian.name,
      prompt = "#tj140__baobian-gain",
      detailed = true,
    })
    room:addTableMark(player, GOT, choice)
    room:handleAddLoseSkills(player, choice, baobian.name)
  end,
}
baobian:addEffect(fk.Damage, gainSpec)
baobian:addEffect(fk.Damaged, gainSpec)

baobian:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baobian.name) and not (data.card and data.card.trueName == "slash")
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = baobian.name, prompt = "#tj140__baobian-draw" })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, baobian.name)
  end,
})

baobian:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(baobian.name) and
      table.find(POOL, function(s) return player:hasSkill(s, true) end)
  end,
  on_cost = function(self, event, target, player, data)
    local owned = table.filter(POOL, function(s) return player:hasSkill(s, true) end)
    local choices = player.room:askToChoices(player, {
      choices = owned,
      min_num = 1,
      max_num = #owned,
      skill_name = baobian.name,
      prompt = "#tj140__baobian-dying",
      cancelable = true,
    })
    if choices and #choices > 0 then
      event:setCostData(self, { choices = choices })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local lose = event:getCostData(self).choices
    room:handleAddLoseSkills(player, "-" .. table.concat(lose, "|-"), baobian.name)
    local n = #lose - player.hp
    if n > 0 and not player.dead then
      room:recover{ who = player, num = n, recoverBy = player, skillName = baobian.name }
    end
  end,
})

-- AI：获得技能按 咆哮 > 神速 > 挑衅 > 精策；濒死只失去最不重要的一个（体力回复至 1 即可）；受伤摸牌总是发动
local PREF = { "tj140__paoxiao", "tj140__shensu", "tj140__tiaoxin", "tj140__jingce" }
baobian:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if (ai.data[6] or ""):startsWith("#tj140__baobian-dying") then
      for i = #PREF, 1, -1 do
        if table.contains(choices, PREF[i]) then return { PREF[i] }, 1 end
      end
    end
    for _, s in ipairs(PREF) do
      if table.contains(choices, s) then return { s }, 1 end
    end
    return { choices[1] }, 0
  end,
})
baobian:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return baobian
