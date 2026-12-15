
local chengfan = fk.CreateSkill{
  name = "chengfan",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    if player:getMark("chengfan_update") == 1 then
      return "chengfan_inner:Q"
    elseif player:getMark("chengfan_update") == 2 then
      return "chengfan_inner:K"
    end
  end,
}

Fk:loadTranslationTable{
  ["chengfan"] = "承帆",
  [":chengfan"] = "锁定技，摸牌阶段，你多摸一张牌，且改为从牌堆或弃牌堆获得等量张点数为10~J的牌。你使用点数不为此区间的牌无次数限制且不计入次数。",

  [":chengfan_inner"] = "锁定技，摸牌阶段，你改为从牌堆或弃牌堆获得等量张点数为10~{1}的牌。你使用点数不为此区间的牌无次数限制且不计入次数。",

  ["$chengfan1"] = "权谨承父兄之托，志保江东基业。",
  ["$chengfan2"] = "权无父兄勇烈，然亦有壮志可酬。",
}

chengfan:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chengfan.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.n = data.n + 1
    local cards = room:getCardsFromPileByRule(".|10~"..(11 + player:getMark("chengfan_update")), data.n, "allPiles")
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, chengfan.name, nil, false, player)
    data.n = 0
  end,
})

chengfan:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(chengfan.name) and
      (data.card.number < 10 or data.card.number > 11 + player:getMark("chengfan_update"))
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})

chengfan:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:hasSkill(chengfan.name) and card and
      (card.number < 10 or card.number > 11 + player:getMark("chengfan_update"))
  end,
})

return chengfan
