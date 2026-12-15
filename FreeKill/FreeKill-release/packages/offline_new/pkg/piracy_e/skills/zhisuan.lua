local zhisuan = fk.CreateSkill {
  name = "ofl__zhisuan",
}

Fk:loadTranslationTable{
  ["ofl__zhisuan"] = "智算",
  [":ofl__zhisuan"] = "每回合限四次，当你使用黑色牌结算结束后，你可以摸一张牌。",
}

zhisuan:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  times = function(self, player)
    return 4 - player:usedSkillTimes(zhisuan.name, Player.HistoryTurn)
  end,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zhisuan.name) and
      data.card.color == Card.Black and player:usedSkillTimes(zhisuan.name, Player.HistoryTurn) < 4
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, zhisuan.name)
  end,
})

return zhisuan
