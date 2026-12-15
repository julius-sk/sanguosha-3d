-- General: 族钟繇 (tj034__zuzhongyao) / Skill: 保族 (tj034__baozu)
-- adapted from ol/pkg/menfa/skills/baozu.lua (FreeKill community package, GPL-3.0)
local tj034__baozu = fk.CreateSkill{
  name = "tj034__baozu",
  tags = { Skill.Family , Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj034__baozu"] = "保族",
  [":tj034__baozu"] = "宗族技，限定技，当同族角色进入濒死状态时，你可以令其横置并回复1点体力，然后你选择一名其他角色，其下个判定阶段在【闪电】、【乐不思蜀】和【兵粮寸断】中选择两个并依次进行判定。每个回合结束，你可以失去一个其它技能复原此技能。",

  ["#tj034__baozu-invoke"] = "保族：你可以令 %dest 横置并回复1点体力",

  ["#tj034__baozu-choose"] = "保族：选择一名其他角色，其下个判定阶段须在【闪电】【乐不思蜀】【兵粮寸断】中选择两个依次判定",

  ["@@tj034__baozu_judge"] = "保族 判定",

  ["#tj034__baozu-judge"] = "保族：选择两种延时锦囊依次进行判定",

  ["#tj034__baozu-reset"] = "保族：你可以失去一个其它技能，复原“保族”",
}

local U = require "packages.utility.utility"

tj034__baozu:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj034__baozu.name) and target.dying and not target.chained and
      U.FamilyMember(player, target) and
      player:getMark("tj034__baozu_used") == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj034__baozu.name,
      prompt = "#tj034__baozu-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- 限定技的已用状态自己记（本技能还有别的效果会增加发动次数，不能直接看 usedSkillTimes）
    room:setPlayerMark(player, "tj034__baozu_used", 1)
    if not target.chained then
      target:setChainState(true)
    end
    if not target.dead and target:isWounded() then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = tj034__baozu.name,
      }
    end
    -- 图鉴版新增：选择一名其他角色，其下个判定阶段在三种延时锦囊里选两个依次判定
    if player.dead then return end
    local tos = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false), min_num = 1, max_num = 1,
      skill_name = tj034__baozu.name, prompt = "#tj034__baozu-choose", cancelable = false,
    })
    if #tos > 0 then
      room:addPlayerMark(tos[1], "@@tj034__baozu_judge", 1)
    end
  end,
})

local JUDGES = {
  lightning = { pattern = ".|2~9|spade", bad = true },
  indulgence = { pattern = ".|.|spade,club,diamond", bad = true },
  supply_shortage = { pattern = ".|.|spade,heart,diamond", bad = true },
}

tj034__baozu:addEffect(fk.EventPhaseStart, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Judge and player:getMark("@@tj034__baozu_judge") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj034__baozu_judge", 0)
    local names = { "lightning", "indulgence", "supply_shortage" }
    local picked = room:askToChoices(player, {
      choices = names, min_num = 2, max_num = 2,
      skill_name = tj034__baozu.name, prompt = "#tj034__baozu-judge", cancelable = false,
    })
    if #picked < 2 then picked = { names[1], names[2] } end
    for _, name in ipairs(picked) do
      if player.dead then return end
      local judge = { who = player, reason = name, pattern = JUDGES[name].pattern }
      room:judge(judge)
      if judge:matchPattern() and not player.dead then
        if name == "lightning" then
          room:damage{ to = player, damage = 3, damageType = fk.ThunderDamage, skillName = "lightning_skill" }
        elseif name == "indulgence" then
          player:skip(Player.Play)
        else
          player:skip(Player.Draw)
        end
      end
    end
  end,
})

-- 每个回合结束，可以失去一个其它技能复原此技能
tj034__baozu:addEffect(fk.TurnEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj034__baozu.name) and player:getMark("tj034__baozu_used") > 0 and
      #table.filter(player:getSkillNameList(), function(s) return s ~= tj034__baozu.name end) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local skills = table.filter(player:getSkillNameList(), function(s) return s ~= tj034__baozu.name end)
    table.insert(skills, "Cancel")
    local choice = player.room:askToChoice(player, {
      choices = skills, skill_name = tj034__baozu.name, prompt = "#tj034__baozu-reset",
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "-" .. event:getCostData(self).choice)
    room:setPlayerMark(player, "tj034__baozu_used", 0)
    player:setSkillUseHistory(tj034__baozu.name, 0, Player.HistoryGame)
  end,
})

local AI = Fk.Ltk.AI
tj034__baozu:addAI(AI.reuse("buyi", AI.InvokeStrategy))

return tj034__baozu
