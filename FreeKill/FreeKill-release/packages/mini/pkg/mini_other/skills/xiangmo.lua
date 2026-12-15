
local xiangmo = fk.CreateSkill {
  name = "mini__xiangmo",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["mini__xiangmo"] = "降魔",
  [":mini__xiangmo"] = "限定技，出牌阶段，你可以选择一种花色，从牌堆中获得此花色每种牌名的伤害牌各一张。"..
  "当你本回合使用这些牌指定一名角色为目标后，你可以令其本回合非锁定技失效。",

  ["#mini__xiangmo"] = "降魔：选择一种花色，获得此花色每种牌名的伤害牌各一张",
  ["@@mini__xiangmo-inhand-turn"] = "降魔",
  ["#mini__xiangmo-invoke"] = "降魔：是否令 %dest 本回合非锁定技失效？",
  ["@@mini__xiangmo-turn"] = "非锁定技失效",

  ["$mini__xiangmo1"] = "终结你的时间，到了！",
  ["$mini__xiangmo2"] = "帝皇降魔歼灭斩！",
}

xiangmo:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#mini__xiangmo",
  can_use = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryGame) == 0
  end,
  card_num = 0,
  target_num = 0,
  interaction = UI.ComboBox { choices = { "log_spade", "log_club", "log_heart", "log_diamond" } },
  on_use = function (self, room, effect)
    local player = effect.from
    local cards, names = {}, {}
    for i = #room.draw_pile, 1, -1 do
      local card = Fk:getCardById(room.draw_pile[i])
      if card.is_damage_card and card:getSuitString(true) == self.interaction.data and
        table.insertIfNeed(names, card.trueName) then
        table.insert(cards, card.id)
      end
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, xiangmo.name, nil, false, player, "@@mini__xiangmo-inhand-turn")
    end
  end,
})

xiangmo:addEffect(fk.TargetSpecified, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and
      table.find(data.use:getMark("@@mini__xiangmo-inhand-turn"), function (mark)
        return mark > 0
      end)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xiangmo.name,
      prompt = "#mini__xiangmo-invoke::"..data.to.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(data.to, "@@mini__xiangmo-turn")
    room:addPlayerMark(data.to, MarkEnum.UncompulsoryInvalidity .. "-turn")
  end,
})

return xiangmo
