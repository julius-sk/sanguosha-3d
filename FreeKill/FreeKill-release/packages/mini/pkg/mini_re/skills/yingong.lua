local yingong = fk.CreateSkill {
  name = "yingong"
}

Fk:loadTranslationTable{
  ["yingong"] = "引弓",
  [":yingong"] = "出牌阶段限一次，你可以收回装备区的武器牌。"..
  "本回合你使用一张攻击范围大于此牌的武器牌后，你可以将手牌中收回的这张牌当一张无次数限制的【杀】使用。",

  ["#yingong"] = "引弓：你可以收回装备区的武器牌",
  ["#yingong-use"] = "引弓：你可以将收回的武器牌当一张无次数限制的【杀】使用",
  ["@@yingong-inhand-turn"] = "引弓",
}

yingong:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#yingong",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  can_use = function (self, player)
    return player:usedSkillTimes(yingong.name, Player.HistoryPhase) == 0 and
      #player:getEquipCards(Card.SubtypeWeapon) > 0
  end,
  on_use = function (self, room, effect)
    local player = effect.from
    room:moveCardTo(player:getEquipCards(Card.SubtypeWeapon), Card.PlayerHand, player, fk.ReasonJustMove, yingong.name, nil, true, player,
      "@@yingong-inhand-turn")
  end,
})

yingong:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(yingong.name) and data.card.sub_type == Card.SubtypeWeapon then
      for _, id in ipairs(player:getCardIds("h")) do
        local card = Fk:getCardById(id)
        if card:getMark("@@yingong-inhand-turn") > 0 and card.sub_type == Card.SubtypeWeapon and
          (data.card:getAttackRange() or 0) > (card:getAttackRange() or 0) and
          #player:getViewAsCardNames(yingong.name, {"slash"}, {id}, nil, { bypass_times = true }) > 0 then
          return true
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, id in ipairs(player:getCardIds("h")) do
      local card = Fk:getCardById(id)
      if card:getMark("@@yingong-inhand-turn") > 0 and card.sub_type == Card.SubtypeWeapon and
        (data.card:getAttackRange() or 0) > (card:getAttackRange() or 0) then
        table.insert(cards, id)
      end
    end
    local use = room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = yingong.name,
      prompt = "#yingong-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
      },
      card_filter = {
        n = 1,
        cards = cards,
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

return yingong
