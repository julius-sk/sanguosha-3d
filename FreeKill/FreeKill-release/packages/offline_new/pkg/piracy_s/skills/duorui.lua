
local duorui = fk.CreateSkill{
  name = "ofl__duorui",
}

Fk:loadTranslationTable {
  ["ofl__duorui"] = "夺锐",
  [":ofl__duorui"] = "出牌阶段限一次，你可以令一名角色的一个技能失效（主公技、限定技、觉醒技除外），"..
  "你获得该技能且不能发动〖夺锐〗，直到其下回合结束或其死亡。",

  ["#ofl__duorui"] = "夺锐：令一名角色一个技能失效且你获得此技能，直到其下回合结束",
  ["#ofl__duorui-choice"] = "夺锐：令 %dest 一个技能失效且你获得此技能，直到其下回合结束",
  ["@ofl__duorui"] = "被夺锐",

  ["$ofl__duorui1"] = "凭强胜强，以锐夺锐！",
  ["$ofl__duorui2"] = "旗搴将斩，阵破锐夺！",
}

local U = require "packages.utility.utility"

duorui:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl__duorui",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(duorui.name, Player.HistoryPhase) == 0 and
      player:getMark(duorui.name) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and
      table.find(to_select:getSkillNameList(), function (s)
        return not table.find({ Skill.Lord, Skill.Limited, Skill.Wake }, function (tag)
          return Fk.skills[s]:hasTag(tag)
        end)
      end)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local skills = table.filter(target:getSkillNameList(), function (s)
      return not table.find({ Skill.Lord, Skill.Limited, Skill.Wake }, function (tag)
        return Fk.skills[s]:hasTag(tag)
      end)
    end)
    local skill = U.askToChooseSkills(player, {
      skill_name = duorui.name,
      skills = skills,
      prompt = "#ofl__duorui-choice::"..target.id,
    })[1]
    room:addTableMarkIfNeed(target, "@ofl__duorui", skill)
    room:addTableMark(player, duorui.name, { target, skill })
    if not player:hasSkill(skill, true) then
      room:addTableMark(player, "ofl__duorui_skills", skill)
      room:handleAddLoseSkills(player, skill)
    end
  end,
})

local spec = {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return table.find(player:getTableMark(duorui.name), function (dat)
      return dat[1] == target
    end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark(duorui.name)
    for i = #mark, 1, -1 do
      if mark[i][1] == target then
        local skill = mark[i][2]
        table.remove(mark, i)
        room:removeTableMark(target, "@ofl__duorui", skill)
        if room:removeTableMark(player, "ofl__duorui_skills", skill) then
          room:handleAddLoseSkills(player, "-"..skill)
        end
      end
    end
    if not player.dead then
      room:setPlayerMark(player, duorui.name, next(mark) and mark or 0)
    end
  end,
}
duorui:addEffect(fk.TurnEnd, spec)
duorui:addEffect(fk.Death, spec)

duorui:addEffect("invalidity", {
  invalidity_func = function(self, player, skill)
    return table.contains(player:getTableMark("@ofl__duorui"), skill.name)
  end
})

return duorui
