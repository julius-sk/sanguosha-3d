local gailan = fk.CreateSkill {
  name = "ofl__gailan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__gailan"] = "该览",
  [":ofl__gailan"] = "锁定技，游戏开始时，你将三张<a href=':ofl__armillary_sphere'>【浑天仪】</a>洗入牌堆（共四张）。"..
  "回合开始时，你将游戏外或弃牌堆中一张<a href=':ofl__armillary_sphere'>【浑天仪】</a>置入装备区。",

  ["#ofl__gailan-prey"] = "该览：将一张【浑天仪】置入装备区",

  ["$ofl__gailan1"] = "遍修文德，管夷吾不费兵车以匡天下。",
  ["$ofl__gailan2"] = "浑仪周天，效平子以数术穷无极之宇。",
}

gailan:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(gailan.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local name = "ofl__armillary_sphere"
    local cards = {
      { name, Card.Diamond, 1 },
      { name, Card.Diamond, 3 },
      { name, Card.Diamond, 10 },
      { name, Card.Diamond, 12 },
    }
    cards = room:prepareDeriveCards(cards, gailan.name)
    room:changeCardArea(room:tableRandomPick(cards, 3), Card.DrawPile)
  end,
})

gailan:addEffect(fk.TurnStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(gailan.name) and
      table.find(table.connect(player.room.discard_pile, player.room.void), function (id)
        return Fk:getCardById(id).name == "ofl__armillary_sphere" and player:canMoveCardIntoEquip(id, false)
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = table.filter(table.connect(room.discard_pile, room.void), function (id)
      return Fk:getCardById(id).name == "ofl__armillary_sphere" and player:canMoveCardIntoEquip(id, false)
    end)
    local card = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = gailan.name,
      cancelable = false,
      pattern = tostring(Exppattern{ id = cards }),
      prompt = "#ofl__gailan-prey",
      expand_pile = cards,
    })
    room:moveCardIntoEquip(player, card, gailan.name, false, player)
  end,
})

return gailan
