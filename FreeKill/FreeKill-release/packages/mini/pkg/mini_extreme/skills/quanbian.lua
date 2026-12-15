local quanbian = fk.CreateSkill {
  name = "mini__quanbian",
  tags = { Skill.Compulsory },
  related_skills = { "miaoji" },
}

Fk:loadTranslationTable{
  ["mini__quanbian"] = "权变",
  [":mini__quanbian"] = "锁定技，当一名角色成为伤害类牌的唯一目标后，若此牌与上一张指定其为目标的伤害类卡牌：颜色相同，"..
  "你获得2点<a href='mini_moulue'>谋略值</a>；牌名相同，你下次发动〖妙计〗<a href='mini_moulue'>谋略值</a>消耗-1（至少为0）。",

  ["$mini__quanbian1"] = "",
  ["$mini__quanbian2"] = "",
}

local miniUtil = require "packages.mini.mini_util"

quanbian:addEffect(fk.TargetConfirmed, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(quanbian.name) and data.card.is_damage_card and data:isOnlyTarget(target) then
      local room = player.room
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if use_event == nil then return end
      local last_use
      room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        if e.id < use_event.id then
          local use = e.data
          if use.card.is_damage_card and table.contains(use.tos, target) then
            last_use = use
            return true
          end
        end
      end, Player.HistoryGame)
      if last_use then
        local choices = {}
        if last_use.card:compareColorWith(data.card) and player:getMark("@mini_moulue") < 5 then
          table.insert(choices, 1)
        end
        if last_use.card.trueName == data.card.trueName then
          table.insert(choices, 2)
        end
        if #choices > 0 then
          event:setCostData(self, {choices = choices })
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local choices = event:getCostData(self).choices
    if table.contains(choices, 1) then
      miniUtil.handleMoulue(player, 2)
    end
    if table.contains(choices, 2) then
      player.room:addPlayerMark(player, "@mini_moulue_discount", 1)
    end
  end,
})

return quanbian
