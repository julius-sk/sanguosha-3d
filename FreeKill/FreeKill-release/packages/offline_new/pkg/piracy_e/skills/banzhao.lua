local banzhao = fk.CreateSkill {
  name = "banzhao",
  tags = { Skill.Compulsory },
  derived_piles = "banzhao_zhao",
}

Fk:loadTranslationTable{
  ["banzhao"] = "班诏",
  [":banzhao"] = "锁定技，当你受到伤害时，防止之；你造成过伤害的回合结束时，你将牌堆顶的一张牌置于你的武将牌上，" ..
  "称为“诏”；你不能使用与你的“诏”点数相同的牌；当你的“诏”数量达到不少于12张时，你死亡。",

  ["banzhao_zhao"] = "诏",
}

banzhao:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(banzhao.name)
  end,
  on_use = function (self, event, target, player, data)
    data:preventDamage()
  end,
})

banzhao:addEffect(fk.TurnEnd, {
  anim_type = "special",
  can_trigger = function (self, event, target, player, data)
    return
      player:hasSkill(banzhao.name) and
      #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player
      end) > 0
  end,
  on_use = function (self, event, target, player, data)
    player:addToPile("banzhao_zhao", player.room:getNCards(1), true, banzhao.name, player)
  end,
})

banzhao:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return
      card and
      player:hasSkill(banzhao.name) and
      table.find(player:getPile("banzhao_zhao"), function (zhao)
        local zhaoNumber = Fk:getCardById(zhao).number
        return zhaoNumber > 0 and zhaoNumber == card.number
      end)
  end,
})

banzhao:addEffect(fk.AfterCardsMove, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return
      #player:getPile("banzhao_zhao") > 11 and
      player:hasSkill(banzhao.name) and
      table.find(data, function (move)
        return move.to == player and move.specialName == "banzhao_zhao"
      end)
  end,
  on_use = function (self, event, target, player, data)
    player.room:killPlayer({ who = player })
  end,
})

return banzhao
