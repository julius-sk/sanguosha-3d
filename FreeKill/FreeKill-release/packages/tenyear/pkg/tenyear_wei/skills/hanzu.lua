
local hanzu = fk.CreateSkill {
  name = "hanzu",
}

Fk:loadTranslationTable{
  ["hanzu"] = "捍族",
  [":hanzu"] = "你对其他角色使用伤害牌结算完毕后，你可以废除至多此牌目标数个装备栏，然后弃置此牌的目标共计至多等量张牌，"..
  "若你废除的装备栏中每有一张牌，你可以获得一张弃置的牌。",

  ["#hanzu-invoke"] = "捍族：你可以废除至多%arg个装备栏，然后弃置此牌目标共计至多等量张牌",
  ["#hanzu-choose"] = "捍族：你可以弃置目标角色共计至多%arg张牌",
  ["#hanzu-discard"] = "捍族：弃置 %dest 至多%arg张牌",
  ["#hanzu-prey"] = "捍族：你可以获得至多%arg张弃置的牌",

  ["$hanzu1"] = "",
  ["$hanzu2"] = "",
}

hanzu:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hanzu.name) and
      data.card.is_damage_card and #player:getAvailableEquipSlots() > 0 and #data.tos > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = room:askToChoices(player, {
      choices = player:getAvailableEquipSlots(),
      min_num = 1,
      max_num = #data.tos,
      skill_name = hanzu.name,
      prompt = "#hanzu-invoke:::"..#data.tos,
      cancelable = true,
    })
    if #choices > 0 then
      event:setCostData(self, { choices = choices })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = event:getCostData(self).choices
    local num, slotsSealed = 0, {}
    for _, slot in ipairs(choices) do
      local subtype = Util.convertSubtypeAndEquipSlot(slot)  ---@cast subtype integer
      local equipmentIndex = (slotsSealed[tostring(subtype)] or 0) + 1
      slotsSealed[tostring(subtype)] = equipmentIndex
      if equipmentIndex <= #player:getEquipments(subtype) then
        num = num + 1
      end
    end
    room:abortPlayerArea(player, choices)
    local n, cards = #choices, {}
    while n > 0 and not player.dead do
      local targets = table.filter(data.tos, function (p)
        return not p:isNude()
      end)
      if not table.find(player:getCardIds("he"), function (id)
        return not player:prohibitDiscard(id)
      end) then
        table.removeOne(targets, player)
      end
      if #targets == 0 then break end
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#hanzu-choose:::"..n,
        skill_name = hanzu.name,
        cancelable = true,
      })
      if #to > 0 then
        to = to[1]
        local ids
        if to == player then
          ids = room:askToDiscard(player, {
            min_num = 1,
            max_num = n,
            include_equip = true,
            skill_name = hanzu.name,
            prompt = "#hanzu-discard::"..to.id..":"..n,
            cancelable = false,
            skip = true,
          })
        else
          ids = room:askToChooseCards(player, {
            target = to,
            min = 1,
            max = n,
            flag = "he",
            skill_name = hanzu.name,
            prompt = "#hanzu-discard::"..to.id..":"..n,
          })
        end
        table.insertTableIfNeed(cards, ids)
        n = n - #cards
        room:throwCard(ids, hanzu.name, to, player)
      else
        break
      end
    end
    if num > 0 and not player.dead then
      cards = table.filter(cards, function (id)
        return table.contains(room.discard_pile, id)
      end)
      if #cards > 0 then
        num = math.min(num, #cards)
        cards = room:askToChooseCards(player, {
          target = player,
          min = 1,
          max = num,
          flag = { card_data = { { hanzu.name, cards } } },
          skill_name = hanzu.name,
          prompt = "#hanzu-prey:::"..num,
          cancelable = true,
        })
        if #cards > 0 then
          room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, hanzu.name, nil, false, player)
        end
      end
    end
  end,
})

return hanzu
