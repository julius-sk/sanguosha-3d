
local quchi = fk.CreateSkill {
  name = "os__quchi",
}

Fk:loadTranslationTable{
  ["os__quchi"] = "驱斥",
  [":os__quchi"] = "出牌阶段限一次，你可以对一名角色造成1点火焰伤害并摸X张牌（X为你以此法及其传导的伤害造成的伤害值）。"..
  "当有连接牌的角色受到此技能造成的伤害时，你重置其连接牌，令此伤害+1。",

  ["#os__quchi"] = "驱斥：对一名角色造成1点火焰伤害并摸伤害值的牌，若其有连接牌，重置其连接牌且此伤害+1",

  ["$os__quchi1"] = "吾父天神之姿，岂得小犬为婿？",
  ["$os__quchi2"] = "犬儿得虎女？梦中亦休要思！",
}

local U = require "packages.utility.utility"

quchi:addEffect("active", {
  prompt = "#os__quchi",
  card_num = 0,
  target_num = 1,
  can_use = function (self, player)
    return player:usedSkillTimes(quchi.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    local eventIdRecord = room.logic:getCurrentEvent().id

    room:damage{
      from = player,
      to = to,
      damage = 1,
      damageType = fk.FireDamage,
      skillName = quchi.name,
    }
    if player:isAlive() then
      local drawNum = 0
      room.logic:getActualDamageEvents(1, function(e)
        local damage = e.data
        if damage.skillName == quchi.name then
          drawNum = drawNum + damage.damage
        end

        return false
      end, nil, eventIdRecord)

      player:drawCards(drawNum, quchi.name)
    end
  end,
})

quchi:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return
      data.skillName == quchi.name and
      data.to and
      table.find(data.to:getCardIds("h"), function(id)
        return U.isConnectedCard(id)
      end)
  end,
  on_use = function (self, event, target, player, data)
    table.forEach(data.to:getCardIds("h"), function (id)
      if U.isConnectedCard(id) then
        U.connectCards(player.room, id)
      end
    end)

    data:changeDamage(1)
  end,
})

return quchi
