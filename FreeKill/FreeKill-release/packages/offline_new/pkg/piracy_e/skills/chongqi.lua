local chongqi = fk.CreateSkill {
  name = "mrss__chongqi",
}

Fk:loadTranslationTable{
  ["mrss__chongqi"] = "重启",
  [":mrss__chongqi"] = "当未来战士的技能结算后，你可以消耗1点能量，重置其一个不带标签的技能。",

  ["#mrss__chongqi-invoke"] = "重启：你可以消耗1点能量，重置 %dest 一个不带标签的技能",
  ["#mrss__chongqi-choice"] = "重启：选择要重置的 %dest 的技能",
}

local U = require "packages.offline_new.ofl_util"
local Util = require "packages.utility.utility"

chongqi:addEffect(fk.AfterSkillEffect, {
  can_trigger = function(self, event, target, player, data)
    return target and player:hasSkill(chongqi.name) and player:getMark("@!mrss_energy") > 0 and
      data.skill:isPlayerSkill(target) and target:hasSkill(data.skill) and not target.dead and
      (target.general:startsWith("mrss2__") or target.deputyGeneral:startsWith("mrss2__")) and
      table.find(target:getSkillNameList(), function (s)
        return #Fk.skill_skels[s].tags == 0
      end)
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = chongqi.name,
      prompt = "#mrss__chongqi-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    U.costEnergy(player, 1, "mrss")
    local skills = table.filter(target:getSkillNameList(), function (s)
      return #Fk.skill_skels[s].tags == 0
    end)
    local choice = Util.askToChooseSkills(player, {
      skill_name = chongqi.name,
      skills = skills,
      prompt = "#mrss__chongqi-choice::"..target.id,
      generals = { target.general }
    })
    local skill = Fk.skills[choice[1]]
    if skill:hasTag(Skill.Quest) then
      room:setPlayerMark(target, MarkEnum.QuestSkillPreName .. skill.name, 0)
    end
    if skill:hasTag(Skill.Switch) then
      room:setPlayerMark(target, MarkEnum.SwithSkillPreName .. skill.name, fk.SwitchYang)
    end
    target:setSkillUseHistory(skill.name, 0, Player.HistoryPhase)
    target:setSkillUseHistory(skill.name, 0, Player.HistoryTurn)
    target:setSkillUseHistory(skill.name, 0, Player.HistoryRound)
    target:setSkillUseHistory(skill.name, 0, Player.HistoryGame)
  end,
})

return chongqi
