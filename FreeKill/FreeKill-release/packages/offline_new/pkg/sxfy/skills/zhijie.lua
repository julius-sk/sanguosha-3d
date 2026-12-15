
local zhijie = fk.CreateSkill {
  name = "sxfy__zhijie",
}

Fk:loadTranslationTable{
  ["sxfy__zhijie"] = "智诫",
  [":sxfy__zhijie"] = "每轮限一次，一名角色出牌阶段开始时，你可以展示其一张手牌。其此阶段前三次使用与此牌类别相同的牌时，你摸一张牌。",

  ["#sxfy__zhijie-invoke"] = "智诫：展示 %dest 的一张手牌，其本阶段使用此类别的牌时，你摸一张牌",
  ["@sxfy__zhijie-phase"] = "智诫",

  ["$sxfy__zhijie1"] = "",
  ["$sxfy__zhijie2"] = "",
}

zhijie:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
  return player:hasSkill(zhijie.name) and target.phase == Player.Play and
    not target:isKongcheng() and player:usedSkillTimes(zhijie.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhijie.name,
      prompt = "#sxfy__zhijie-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = zhijie.name,
    })
    local type = Fk:getCardById(card):getTypeString()
    target:showCards(card)
    if not player.dead then
      room:setPlayerMark(player, "@sxfy__zhijie-phase", type)
    end
  end,
})

zhijie:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Play and
      data.card:getTypeString() == player:getMark("@sxfy__zhijie-phase") and
      player:usedEffectTimes(self.name, Player.HistoryPhase) < 3
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, zhijie.name)
  end,
})

return zhijie
