local gaoshic = fk.CreateSkill {
  name = "gaoshic",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["gaoshic"] = "高世",
  [":gaoshic"] = "锁定技，你使用牌结算结束后，若此牌非因此法获得，你获得一张字数大于等于此牌的非伤害牌（不计入手牌上限）；"..
  "否则你本回合不能使用字数小于等于此牌的牌。",

  ["@@gaoshic-inhand"] = "高世",
  ["@gaoshic-turn"] = "高世",

  ["$gaoshic1"] = "",
  ["$gaoshic2"] = "",
}

gaoshic:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = data.card:getNameLength()
    if #data:getMark("@@gaoshic-inhand") == 0 then
      local cards = table.filter(room.draw_pile, function (id)
        local card = Fk:getCardById(id)
        return not card.is_damage_card and card:getNameLength() >= n
      end)
      if #cards > 0 then
        room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, gaoshic.name, nil, false, player,
          "@@gaoshic-inhand")
      end
    else
      room:setPlayerMark(player, "@gaoshic-turn", math.max(player:getMark("@gaoshic-turn"), n))
    end
  end,
})

gaoshic:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if card then
      return card:getNameLength() <= player:getMark("@gaoshic-turn") and
        not table.contains(player:getTableMark("@shimin-turn"), card:getTypeString().."_char")
    end
  end,
})

gaoshic:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    return card:getMark("@@gaoshic-inhand") > 0
  end,
})

return gaoshic
