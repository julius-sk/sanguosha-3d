
local xiantu = fk.CreateSkill {
  name = "wzzz__xiantu",
}

Fk:loadTranslationTable{
  ["wzzz__xiantu"] = "献图",
  [":wzzz__xiantu"] = "其他角色的出牌阶段开始时，你可以摸三张牌，然后交给其两张牌。此阶段结束时，若其此阶段未杀死过角色，你失去1点体力。",

  ["#wzzz__xiantu-invoke"] = "献图：你可以摸三张牌并交给 %dest 两张牌",
  ["#wzzz__xiantu-give"] = "献图：交给 %dest 两张牌",

  ["$wzzz__xiantu1"] = "蜀道崎岖，特献此图！",
  ["$wzzz__xiantu2"] = "吾言非虚，何故迟迟未发？",
}

xiantu:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  audio_index = 1,
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(xiantu.name) and target.phase == Player.Play and
      not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = xiantu.name,
      prompt = "#wzzz__xiantu-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "wzzz__xiantu_record-phase", 1)
    player:drawCards(3, xiantu.name)
    if player:isNude() or target == player then return end
    local cards = room:askToCards(player, {
      skill_name = xiantu.name,
      include_equip = true,
      min_num = 2,
      max_num = 2,
      prompt = "#wzzz__xiantu-give::"..target.id,
      cancelable = false,
    })
    room:moveCardTo(cards, Player.Hand, target, fk.ReasonGive, xiantu.name, nil, false, player)
  end,
})

xiantu:addEffect(fk.EventPhaseEnd, {
  anim_type = "negative",
  audio_index = 2,
  can_trigger = function(self, event, target, player, data)
    return
      player:getMark("wzzz__xiantu_record-phase") > 0 and
      player:isAlive() and
      #player.room.logic:getEventsOfScope(GameEvent.Death, 1, function(e)
        return e.data.killer == target
      end, Player.HistoryPhase) == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, 1, xiantu.name)
  end,
})

return xiantu
