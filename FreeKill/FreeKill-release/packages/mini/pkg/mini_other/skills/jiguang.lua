
local jiguang = fk.CreateSkill{
  name = "mini__jiguang",
  related_skills = { "mini__xiangmo" },
}

Fk:loadTranslationTable{
  ["mini__jiguang"] = "极光",
  [":mini__jiguang"] = "出牌阶段开始时，你选择获得<a href=':aurora_sword'>【极光剑】</a><a href=':aurora_shield'>【极光盾】</a>中的一张。"..
  "若你的装备区里有【极光剑】和【极光盾】，你销毁这两张牌并将<a href=':emperor_halberd'>【帝皇战戟】</a>置入装备区"..
  "（当此牌首次置入你的装备区后，你获得〖降魔〗）。以上装备牌离开你的区域时销毁。",

  ["#mini__jiguang-prey"] = "极光：获得一张专属装备",

  ["$mini__jiguang1"] = "木之伸曲，水之掩藏，火土之烈岩，金之肃革！",
  ["$mini__jiguang2"] = "帝皇战戟！",
}

local weapons = {
  { "aurora_sword", Card.Diamond, 11 },
  { "aurora_shield", Card.Diamond, 12 },
}

jiguang:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiguang.name) and player.phase == Player.Play and
      table.find(player.room:prepareDeriveCards(weapons, jiguang.name), function (id)
        return player.room:getCardArea(id) == Card.Void
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(room:prepareDeriveCards(weapons, jiguang.name), function (id)
      return room:getCardArea(id) == Card.Void
    end)
    local card = room:askToChooseCard(player, {
      target = player,
      flag = { card_data = { { "equip", cards } } },
      skill_name = jiguang.name,
      prompt = "#mini__jiguang-prey",
    })
    room:setCardMark(Fk:getCardById(card), MarkEnum.DestructOutMyArea, 1)
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, jiguang.name, nil, false, player)
  end,
})

jiguang:addEffect(fk.AfterCardsMove, {
  anim_type = "big",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(jiguang.name) and
      #table.filter(player:getCardIds("e"), function (id)
        return table.contains(player.room:prepareDeriveCards(weapons, jiguang.name), id)
      end) == 2 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerEquip then
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = room:prepareDeriveCards(weapons, jiguang.name)
    room:sendLog{
      type = "#DestructCards",
      card = Card:getIdList(cards),
    }
    room:moveCardTo(cards, Card.Void, nil, fk.ReasonJustMove)
    if not player.dead then
      local card = room:printCard("emperor_halberd", Card.Diamond, 13)
      if player:canMoveCardIntoEquip(card, true) then
        room:setCardMark(card, MarkEnum.DestructOutMyArea, 1)
        room:moveCardIntoEquip(player, card, jiguang.name, true, player)
      end
    end
  end,
})

return jiguang
