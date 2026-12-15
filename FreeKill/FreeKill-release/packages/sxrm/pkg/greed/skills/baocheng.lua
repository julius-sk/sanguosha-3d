
local baocheng = fk.CreateSkill {
  name = "baocheng",
}

Fk:loadTranslationTable{
  ["baocheng"] = "保城",
  [":baocheng"] = "与你距离1以内的角色每回合首次成为【杀】的唯一目标后，你可以将之改为【兵临城下】；"..
  "此牌亮出<font color='red'>♥</font>牌时，你可以令其获得这些<font color='red'>♥</font>牌，然后此牌再亮出两倍数量的牌。",

  ["#baocheng-invoke"] = "保城：是否将对%dest使用的【杀】改为【兵临城下】？",
  ["#baocheng-prey"] = "保城：是否令 %dest 获得亮出的<font color='red'>♥</font>牌，再亮出%arg张牌？",
}

baocheng:addEffect(fk.TargetConfirmed, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(baocheng.name) and
      data.card.trueName == "slash" and data:isOnlyTarget(target) and
      target:compareDistance(player, 1, "<=") then
      local mark = player:getMark("baocheng-turn")
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if use_event == nil then return end
      if mark == 0 then
        player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
          local use = e.data
          if use.card.trueName == "slash" and #use.tos == 1 and use.tos[1] == target then
            mark = e.id
            player.room:setPlayerMark(player, "baocheng-turn", mark)
            return true
          end
        end, Player.HistoryTurn)
      end
      return mark == use_event.id
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = baocheng.name,
      prompt = "#baocheng-invoke::"..target.id,
    }) then
      event:setCostData(self, { target = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeCard("mobile__enemy_at_the_gates")
    data.extra_data = data.extra_data or {}
    data.extra_data.baocheng = player
  end,
})

baocheng:addEffect(fk.PreCardEffect, {
  can_refresh = function(self, event, target, player, data)
    return (data.extra_data or {}).baocheng and
      data.card.name == "mobile__enemy_at_the_gates"
  end,
  on_refresh = function(self, event, target, player, data)
    data:changeCardSkill("baocheng__enemy_at_the_gates_skill")
  end,
})

return baocheng
