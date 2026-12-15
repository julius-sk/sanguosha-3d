
local diyu = fk.CreateSkill {
  name = "diyu",
  related_skills = { "benghuai", "tongji", "bihun", "yiju" },
}

Fk:loadTranslationTable{
  ["diyu"] = "低语",
  [":diyu"] = "每轮开始时，你可以令一名角色本轮造成的伤害+1，然后你从〖崩坏〗〖同疾〗〖弼昏〗〖义拒〗中"..
  "选择一个未选择过的技能令其获得。",

  ["#diyu-choose"] = "低语：令一名角色本轮造成伤害+1，然后令其获得一个负面技能",
  ["#diyu-choice"] = "低语：令 %dest 获得一个负面技能",
  ["@diyu-round"] = "造成伤害+",
}

local U = require "packages.utility.utility"

diyu:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(diyu.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = diyu.name,
      prompt = "#diyu-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addPlayerMark(to, "@diyu-round", 1)
    local skills = table.filter({ "benghuai", "tongji", "bihun", "yiju" }, function (s)
      return not table.contains(player:getTableMark(diyu.name), s) and not to:hasSkill(s, true)
    end)
    if #skills > 0 then
      local choice = U.askToChooseSkills(player, {
        skill_name = diyu.name,
        skills = skills,
        prompt = "#diyu-choice::"..to.id,
      })[1]
      room:addTableMark(player, diyu.name, choice)
      room:handleAddLoseSkills(to, choice)
    end
  end,
})

diyu:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@diyu-round") > 0
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark("@diyu-round"))
  end,
})

diyu:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, diyu.name, 0)
end)

return diyu
