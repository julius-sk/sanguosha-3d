local shuangmo = fk.CreateSkill {
  name = "mrss__shuangmo",
}

local U = require "packages.utility.utility"

Fk:loadTranslationTable{
  ["mrss__shuangmo"] = "双魔",
  [":mrss__shuangmo"] = "每次变身限一次，当一名其他角色阵亡时，你可以获得其一个技能，若如此做，本次变身期间你于回合结束时额外执行一个"..
  "该角色操控的回合。",

  ["#mjs__shuangmo-invoke"] = "双魔：获得 %dest 的一个技能，本次变身期间你于回合结束时执行一个该角色操控的额外回合",
}

shuangmo:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shuangmo.name) and
      #target:getSkillNameList() > 0 and player:getMark(shuangmo.name) == 0
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = shuangmo.name,
      prompt = "#mjs__shuangmo-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = U.askToChooseSkills(player, {
      skill_name = shuangmo.name,
      skills = target:getSkillNameList(),
      prompt = "#mjs__shuangmo-invoke::"..target.id,
      generals = { target.general }
    })
    room:handleAddLoseSkills(player, choice[1])
    room:setPlayerMark(player, shuangmo.name, target)
  end,
})

shuangmo:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shuangmo.name) and
      player:getMark(shuangmo.name) ~= 0 and not (data.extra_data or {}).mjs__shuangmo
  end,
  on_use = function(self, event, target, player, data)
    player:gainAnExtraTurn(true, shuangmo.name, nil, { mjs__shuangmo = player:getMark(shuangmo.name) })
  end,

  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.mjs__shuangmo
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data.mjs__shuangmo:uncontrol(player)
  end,
})

shuangmo:addEffect(fk.BeforeTurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.mjs__shuangmo
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data.mjs__shuangmo:control(player)
  end,
})

shuangmo:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, shuangmo.name, 0)
end)

return shuangmo
