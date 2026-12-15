
local huajing = fk.CreateSkill {
  name = "cqym__huajing",
}

Fk:loadTranslationTable{
  ["cqym__huajing"] = "化境",
  [":cqym__huajing"] = "游戏开始时，你获得六个额外武器栏；出牌阶段限一次，你可以展示至多四张手牌，从游戏外将至多X张专属武器牌置入你的装备区"..
  "（X为其中花色数）。",

  ["#cqym__huajing"] = "化境：展示至多四张手牌，获得等量花色张专属武器",
  ["#cqym__huajing-prey"] = "化境：将至多%arg张专属武器置入你的装备区",

  ["$cqym__huajing1"] = "瞬息之间，已蕴森罗万象之法！",
  ["$cqym__huajing2"] = "万般兵器，皆由吾心所化！",
}

local weapons = {
  { "huajing_e_sword", Card.NoSuit, 0 },
  { "huajing_e_blade", Card.NoSuit, 0 },
  { "huajing_e_axe", Card.NoSuit, 0 },
  { "huajing_e_halberd", Card.NoSuit, 0 },
  { "huajing_e_lance", Card.NoSuit, 0 },
  { "huajing_e_bow", Card.NoSuit, 0 },
}

huajing:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#cqym__huajing",
  min_card_num = 1,
  max_card_num = 4,
  target_num = 0,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < 4 and table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local suits = {}
    for _, id in ipairs(effect.cards) do
      table.insertIfNeed(suits, Fk:getCardById(id).suit)
    end
    table.removeOne(suits, Card.NoSuit)
    player:showCards(effect.cards)
    if player.dead or #suits == 0 then return end
    local cards = table.filter(room:prepareDeriveCards(weapons, huajing.name), function (id)
      return player:canMoveCardIntoEquip(id, false)
    end)
    if #cards > 0 then
      cards = room:askToChooseCards(player, {
        target = player,
        min = 0,
        max = #suits,
        flag = { card_data = { { huajing.name, cards } } },
        skill_name = huajing.name,
        prompt = "#cqym__huajing-prey:::"..#suits,
      })
      room:moveCardIntoEquip(player, cards, huajing.name, false, player)
    end
  end,
})

huajing:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huajing.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local slots = {}
    for _ = 1, 6 do
      table.insert(slots, Player.WeaponSlot)
    end
    player.room:addPlayerEquipSlots(player, slots)
  end,
})

return huajing
