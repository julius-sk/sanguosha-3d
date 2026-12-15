
local qunxiang = fk.CreateSkill {
  name = "qunxiang",
}

Fk:loadTranslationTable{
  ["qunxiang"] = "群象",
  [":qunxiang"] = "回合开始时或你受到伤害后，你可以弃置一张牌并随机恢复两个装备栏，然后从牌堆或弃牌堆将两张【南蛮入侵】置入你的装备区，"..
  "若没有【南蛮入侵】则改为置入随机装备牌。",

  ["#qunxiang-invoke"] = "群象：你可以弃置一张牌，随机恢复两个装备栏，将两张【南蛮入侵】置入装备区",

  ["$qunxiang1"] = "",
  ["$qunxiang2"] = "",
}

local spec = {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qunxiang.name) and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = qunxiang.name,
      cancelable = true,
      prompt = "#qunxiang-invoke",
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, qunxiang.name, player, player)
    if player.dead then return end
    local slots = table.filter(player.sealedSlots, function(slot)
      return slot ~= Player.JudgeSlot and slot ~= Player.HandSlot
    end)
    room:resumePlayerArea(player, room:tableRandomPick(slots, 2))
    if player.dead then return end
    local ids = room:getCardsFromPileByRule("savage_assault", 2)
    if #ids < 2 then
      table.insertTable(ids, room:getCardsFromPileByRule("savage_assault", 2 - #ids, "discardPile"))
    end
    if #ids < 2 then
      local equipMap = {}
      for _, id in ipairs(table.connect(room.draw_pile, room.discard_pile)) do
        local sub_type = Fk:getCardById(id).sub_type
        if Fk:getCardById(id).type == Card.TypeEquip and player:canMoveCardIntoEquip(id, false) then
          local list = equipMap[tostring(sub_type)] or {}
          table.insert(list, id)
          equipMap[tostring(sub_type)] = list
        end
      end
      local sub_types = {}
      for k, _ in pairs(equipMap) do
        table.insert(sub_types, k)
      end
      sub_types = room:tableRandomPick(sub_types, 2 - #ids)
      for _, sub_type in ipairs(sub_types) do
        table.insert(ids, room:tableRandomPick(equipMap[sub_type]))
      end
    end
    local cards = {}
    slots = player:getAvailableEquipSlots()
    for _, id in ipairs(ids) do
      if Fk:getCardById(id).type == Card.TypeEquip then
        table.removeOne(slots, Util.convertSubtypeAndEquipSlot(Fk:getCardById(id).sub_type))
        table.insert(cards, Fk:getCardById(id))
      end
    end
    local mapper = {
      WeaponSlot = "weapon",
      ArmorSlot = "armor",
      OffensiveRideSlot = "offensive_horse",
      DefensiveRideSlot = "defensive_horse",
      TreasureSlot = "treasure",
    }
    for _, id in ipairs(ids) do
      if Fk:getCardById(id).trueName == "savage_assault" then
        local card = Fk:cloneCard(mapper[slots[#slots]].."__qunxiang", nil, nil, nil, id)
        table.insert(cards, card)
        table.remove(slots, #slots)
      end
    end
    room:moveCardIntoEquip(player, cards, qunxiang.name, false, player)
  end,
}

qunxiang:addEffect(fk.TurnStart, spec)
qunxiang:addEffect(fk.Damaged, spec)

return qunxiang
