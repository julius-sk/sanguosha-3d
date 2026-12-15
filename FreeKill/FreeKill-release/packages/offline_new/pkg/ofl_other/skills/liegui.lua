
local liegui = fk.CreateSkill {
  name = "ofl_qg__liegui",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["ofl_qg__liegui"] = "猎鬼",
  [":ofl_qg__liegui"] = "转换技，你使用【杀】时，可以：<br>阳：令一名角色重铸至少一张牌；阴：多指定任意有明置牌的角色。<br>"..
  "结算后，你对一名目标角色造成1点伤害。",

  ["#ofl_qg__liegui-yang"] = "猎鬼：你可以令一名角色重铸至少一张牌",
  ["#ofl_qg__liegui-recast"] = "猎鬼：请重铸至少一张牌",
  ["#ofl_qg__liegui-yin"] = "猎鬼：你可以为此【杀】多指定任意有明置牌的角色为目标",
  ["#ofl_qg__liegui-damage"] = "猎鬼：对一名目标角色造成1点伤害",
}

liegui:addEffect(fk.CardUsing, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(liegui.name) and
      data.card.trueName == "slash" then
      if player:getSwitchSkillState(liegui.name) == fk.SwitchYang then
        return table.find(player.room.alive_players, function(p)
          return not p:isNude()
        end)
      else
        return table.find(data:getExtraTargets({ bypass_distances = true }), function (p)
          return table.find(p:getCardIds("h"), function (id)
            return Fk:getCardById(id):getMark("ofl_qg__xiongxiang-inhand") > 0
          end) ~= nil
        end)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player:getSwitchSkillState(liegui.name) == fk.SwitchYang then
      local targets = table.filter(room.alive_players, function(p)
        return not p:isNude()
      end)
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = liegui.name,
        prompt = "#ofl_qg__liegui-yang",
        cancelable = true,
      })
      if #to > 0 then
        event:setCostData(self, { tos = to })
        return true
      end
    else
      local targets = table.filter(data:getExtraTargets({ bypass_distances = true }), function (p)
        return table.find(p:getCardIds("h"), function (id)
          return Fk:getCardById(id):getMark("ofl_qg__xiongxiang-inhand") > 0
        end) ~= nil
      end)
      local tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = #targets,
        targets = targets,
        skill_name = liegui.name,
        prompt = "#ofl_qg__liegui-yin",
        cancelable = true,
      })
      if #tos > 0 then
        room:sortByAction(tos)
        event:setCostData(self, { tos = tos })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    data.extra_data.ofl_qg__liegui = true
    if player:getSwitchSkillState(liegui.name, true) == fk.SwitchYang then
      local to = event:getCostData(self).tos[1]
      local cards = room:askToCards(to, {
        min_num = 1,
        max_num = 999,
        include_equip = true,
        skill_name = liegui.name,
        prompt = "#ofl_qg__liegui-recast",
        cancelable = false,
      })
      room:recastCard(cards, to, liegui.name)
    else
      for _, p in ipairs(event:getCostData(self).tos) do
        data:addTarget(p)
      end
    end
  end,
})

liegui:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(liegui.name) and
      data.card.trueName == "slash" and data.extra_data and data.extra_data.ofl_qg__liegui and
      table.find(data.tos, function (p)
        return not p.dead
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = data.tos,
      skill_name = liegui.name,
      prompt = "#ofl_qg__liegui-damage",
      cancelable = false,
    })[1]
    room:damage{
      from = player,
      to = to,
      damage = 1,
      skillName = liegui.name,
    }
  end,
})

return liegui
