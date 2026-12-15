local liyu = fk.CreateSkill {
  name = "ofl2__liyu",
}

Fk:loadTranslationTable{
  ["ofl2__liyu"] = "利驭",
  [":ofl2__liyu"] = "出牌阶段限两次，你可以获得一名其他角色的一张牌，若如此做，本回合你使用【杀】或【决斗】造成的伤害+1，"..
  "然后其视为对你使用一张【决斗】。",

  ["#ofl2__liyu"] = "利驭：获得一名角色一张牌，本回合你使用【杀】和【决斗】伤害+1，其视为对你使用【决斗】",
  ["@ofl2__liyu_buff-turn"] = "利驭 伤害+",
}

liyu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl2__liyu",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(liyu.name, Player.HistoryPhase) < 2
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isNude()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = room:askToChooseCard(player, {
      target = target,
      flag = "he",
      skill_name = liyu.name,
    })
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, liyu.name, nil, false, player)

    room:addPlayerMark(player, "@ofl2__liyu_buff-turn")
    if player.dead or target.dead then return end
    room:useVirtualCard("duel", nil, target, player, liyu.name)
  end,
})

liyu:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if
      not (
        target == player and
        player:getMark("@ofl2__liyu_buff-turn") > 0 and
        (data.card.trueName == "slash" or data.card.name == "duel")
      )
    then
      return false
    end

    local cardEffectData = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
    if cardEffectData then
      local cardEffectEvent = cardEffectData.data
      return data.from and cardEffectEvent.from == data.from
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(player:getMark("@ofl2__liyu_buff-turn"))
  end,
})

return liyu
