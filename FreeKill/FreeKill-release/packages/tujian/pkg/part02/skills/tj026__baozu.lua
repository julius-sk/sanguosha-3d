-- General: 族钟会 (tj026__zuzhonghui) / Skill: 保族 (tj026__baozu)
-- adapted from ol/pkg/menfa/skills/baozu.lua; the judge part follows tenyear/pkg/tenyear_sp/skills/lishi.lua
-- (FreeKill community packages, GPL-3.0)
local baozu = fk.CreateSkill{
  name = "tj026__baozu",
  tags = { Skill.Family, Skill.Limited },
}

local U = require "packages.utility.utility"

-- register this general (trueName "zuzhonghui") as a member of the 颍川钟 clan
U.addFamilyMember("zuzhonghui", "yingchuan_zhong")

Fk:loadTranslationTable{
  ["tj026__baozu"] = "保族",
  [":tj026__baozu"] = "宗族技，限定技，当同族角色进入濒死状态时，你可以令其横置并回复1点体力，然后你选择一名其他角色，其下个判定阶段在【闪电】、【乐不思蜀】和【兵粮寸断】中选择两个并依次进行判定。每个回合结束，你可以失去一个其它技能复原此技能。",

  ["#tj026__baozu-invoke"] = "保族：你可以令 %dest 横置并回复1点体力",
  ["#tj026__baozu-choose"] = "保族：选择一名其他角色，其下个判定阶段需进行两种延时锦囊的判定",
  ["@@tj026__baozu_judge"] = "保族 判定",
  ["#tj026__baozu-judge"] = "保族：请选择两种延时锦囊依次进行判定",
  ["#tj026__baozu-reset"] = "保族：你可以失去一个其他技能，复原“保族”",
}

baozu:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(baozu.name) and target.dying and not target.dead and
      U.FamilyMember(player, target) and
      player:usedSkillTimes(baozu.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = baozu.name,
      prompt = "#tj026__baozu-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not target.chained then
      target:setChainState(true)
    end
    if not target.dead and target:isWounded() then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = baozu.name,
      }
    end
    if player.dead then return end
    local others = room:getOtherPlayers(player, false)
    if #others == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = others,
      min_num = 1,
      max_num = 1,
      prompt = "#tj026__baozu-choose",
      skill_name = baozu.name,
      cancelable = false,
    })[1] or others[1]
    room:setPlayerMark(to, "@@tj026__baozu_judge", 1)
  end,
})

baozu:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Judge and player:getMark("@@tj026__baozu_judge") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj026__baozu_judge", 0)
    local all_choices = { "lightning", "indulgence", "supply_shortage" }
    local choices = room:askToChoices(player, {
      choices = all_choices,
      min_num = 2,
      max_num = 2,
      skill_name = baozu.name,
      prompt = "#tj026__baozu-judge",
      cancelable = false,
    })
    if #choices < 2 then
      choices = { "lightning", "indulgence" }
    end
    for _, name in ipairs(choices) do
      if player.dead then return end
      if name == "lightning" then
        local judge = {
          who = player,
          reason = "lightning",
          pattern = ".|2~9|spade",
        }
        room:judge(judge)
        if judge:matchPattern() and not player.dead then
          room:damage{
            to = player,
            damage = 3,
            damageType = fk.ThunderDamage,
            skillName = "lightning_skill",
          }
        end
      elseif name == "indulgence" then
        local judge = {
          who = player,
          reason = "indulgence",
          pattern = ".|.|spade,club,diamond",
        }
        room:judge(judge)
        if judge:matchPattern() and not player.dead then
          player:skip(Player.Play)
        end
      elseif name == "supply_shortage" then
        local judge = {
          who = player,
          reason = "supply_shortage",
          pattern = ".|.|spade,heart,diamond",
        }
        room:judge(judge)
        if judge:matchPattern() and not player.dead then
          player:skip(Player.Draw)
        end
      end
    end
  end,
})

-- at the end of every turn: lose another skill to restore this limited skill
baozu:addEffect(fk.TurnEnd, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(baozu.name, true) and not player.dead and
      player:usedSkillTimes(baozu.name, Player.HistoryGame) > 0 and
      table.find(player:getSkillNameList(), function (s)
        return s ~= baozu.name
      end) ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local skills = table.filter(player:getSkillNameList(), function (s)
      return s ~= baozu.name
    end)
    table.insert(skills, "Cancel")
    local choice = room:askToChoice(player, {
      choices = skills,
      skill_name = baozu.name,
      prompt = "#tj026__baozu-reset",
      detailed = true,
    })
    if choice ~= "Cancel" and table.contains(skills, choice) then
      room:handleAddLoseSkills(player, "-"..choice)
      player:setSkillUseHistory(baozu.name, 0, Player.HistoryGame)
    end
  end,
})

-- AI: save a dying friend (clan member); the judge curse goes to an enemy; the cursed picks 闪电+兵粮;
-- never trades away another skill to reset (Cancel).
baozu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3] or ""))
    return to ~= nil and ai:isFriend(to)
  end,
})
baozu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) then return { p }, 1 end
    end
    return { targets[1] }, 1
  end,
})
baozu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "Cancel") then return { "Cancel" }, 0 end
    if table.contains(choices, "supply_shortage") and table.contains(choices, "lightning") then
      return { "lightning", "supply_shortage" }, 1
    end
    return table.slice(choices, 1, 3), 1
  end,
})

return baozu
