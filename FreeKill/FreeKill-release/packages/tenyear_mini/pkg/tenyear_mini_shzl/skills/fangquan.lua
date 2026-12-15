
local fangquan = fk.CreateSkill {
  name = "ty_m__fangquan",
}

Fk:loadTranslationTable{
  ["ty_m__fangquan"] = "放权",
  [":ty_m__fangquan"] = "你可以跳过出牌阶段，若如此做，此回合结束时，你可以弃置一张手牌并选择一名其他角色，令其获得一个额外的回合。"..
  "此额外回合内该角色首次造成伤害时，你回复1点体力。",

  ["$ty_m__fangquan1"] = "唉，这可如何是好啊！",
  ["$ty_m__fangquan2"] = "哎，你办事儿，我放心~",
}

fangquan:addEffect(fk.EventPhaseChanging, {
  anim_type = "support",
  audio_index = 1,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fangquan.name) and data.phase == Player.Play and not data.skipped
  end,
  on_use = function (self, event, target, player, data)
    data.skipped = true
  end,
})

fangquan:addEffect(fk.TurnEnd, {
  anim_type = "support",
  audio_index = 2,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:usedSkillTimes(fangquan.name, Player.HistoryTurn) > 0 and
      not player.dead and not player:isKongcheng() and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".|.|.|hand",
      skill_name = fangquan.name,
      prompt = "#fangquan-choose",
      cancelable = true,
      will_throw = true,
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, {tos = tos, cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, fangquan.name, player, player)
    local to = event:getCostData(self).tos[1]
    if not to.dead then
      to:gainAnExtraTurn(true, fangquan.name, nil, { from = player })
    end
  end,
})

fangquan:addEffect(fk.DamageCaused, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if target and target:getCurrentExtraTurnReason() == fangquan.name and
      player:isWounded() and not player.dead and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 then
      local turn_event = player.room.logic:getCurrentEvent():findParent(GameEvent.Turn)
      if turn_event and turn_event.data.extra_data and turn_event.data.extra_data.from == player then
        local damage_event = player.room.logic:getActualDamageEvents(1, function (e)
          return e.data.from == target
        end, Player.HistoryTurn)
        return #damage_event == 1 and damage_event[1].data == data
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = fangquan.name,
    }
  end,
})

return fangquan
