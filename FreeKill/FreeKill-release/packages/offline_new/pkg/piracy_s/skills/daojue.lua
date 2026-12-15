local daojue = fk.CreateSkill{
  name = "ofl__daojue",
}

local U = require "packages.utility.utility"

Fk:loadTranslationTable{
  ["ofl__daojue"] = "道绝",
  [":ofl__daojue"] = "当你使用【杀】指定唯一目标时，你可以与其交换武将牌上的一个技能直到本回合结束。",

  ["#ofl__daojue-invoke"] = "道绝：你可以与 %dest 交换一个技能直到回合结束",
  ["#ofl__daojue-choice"] = "道绝：选择要与 %dest 交换的技能",
}

local daojueFunc = function (player)
  local skills = {}
  for _, s in ipairs(player:getSkillNameList()) do
    if table.contains(Fk.generals[player.general]:getSkillNameList(true), s) then
      table.insert(skills, s)
    end
    if player.deputyGeneral ~= "" and
      table.contains(Fk.generals[player.deputyGeneral]:getSkillNameList(true), s) then
      table.insert(skills, s)
    end
  end
  return skills
end

daojue:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(daojue.name) and not data.cancelled and
      data.card.trueName == "slash" and data:isOnlyTarget(data.to) and
      #daojueFunc(player) > 0 and #daojueFunc(data.to) > 0
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = daojue.name,
      prompt = "#ofl__daojue-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skill1 = U.askToChooseSkills(player, {
      skill_name = daojue.name,
      skills = daojueFunc(player),
      prompt = "#ofl__daojue-choice::"..data.to.id,
    })[1]
    local skill2 = U.askToChooseSkills(player, {
      skill_name = daojue.name,
      skills = daojueFunc(data.to),
      prompt = "#ofl__daojue-choice::"..data.to.id,
    })[1]
    local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
    if turn_event ~= nil then
      turn_event:addCleaner(function()
        room:handleAddLoseSkills(player, skill1.."|-"..skill2)
        room:handleAddLoseSkills(data.to, "-"..skill1.."|"..skill2)
      end)
      room:handleAddLoseSkills(player, "-"..skill1.."|"..skill2)
      room:handleAddLoseSkills(data.to, skill1.."|-"..skill2)
    end
  end,
})

return daojue
