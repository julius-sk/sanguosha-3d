local yinbing = fk.CreateSkill {
  name = "mini__yinbing",
  derived_piles = "yinbing",
}

Fk:loadTranslationTable{
  ["mini__yinbing"] = "引兵",
  [":mini__yinbing"] = "弃牌阶段开始时，你可以将任意张非基本牌置于你的武将牌上。当你受到【杀】或【决斗】造成的伤害后，"..
  "你移去一张“引兵”牌并摸一张牌。",

  ["#mini__yinbing-ask"] = "引兵：你可以将任意张非基本牌置于你的武将牌上",
  ["#mini__yinbing-remove"] = "引兵：你需移去一张“引兵”牌并摸一张牌",

  ["$mini__yinbing1"] = "我替主公抵挡一阵。",
  ["$mini__yinbing2"] = "你的对手，是我！"
}

yinbing:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yinbing.name) and player.phase == Player.Discard and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      skill_name = yinbing.name,
      min_num = 1,
      max_num = 999,
      include_equip = true,
      pattern = ".|.|.|.|.|^basic",
      prompt = "#mini__yinbing-ask",
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile("yinbing", event:getCostData(self).cards, false, yinbing.name)
  end,
})

yinbing:addEffect(fk.Damaged, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yinbing.name) and #player:getPile("yinbing") > 0 and
      data.card and (data.card.trueName == "slash" or data.card.name == "duel")
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = player:getPile("yinbing")
    if #cards > 1 then
      cards = room:askToCards(player, {
        skill_name = yinbing.name,
        min_num = 1,
        max_num = 1,
        include_equip = false,
        pattern = ".|.|.|yinbing",
        prompt = "#mini__yinbing-remove",
        expand_pile = "yinbing",
        cancelable = false,
      })
    end
    room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, yinbing.name, nil, true, player)
    if not player.dead then
      player:drawCards(1, yinbing.name)
    end
  end,
})

return yinbing
