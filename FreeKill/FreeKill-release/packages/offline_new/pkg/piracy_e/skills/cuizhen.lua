
local cuizhen = fk.CreateSkill{
  name = "ofl__cuizhen",
}

Fk:loadTranslationTable{
  ["ofl__cuizhen"] = "摧阵",
  [":ofl__cuizhen"] = "回合开始时，你可以弃置任意张装备牌，然后选择一项：1.废除一名角色对应副类别的装备栏；2.废除等量名角色的武器栏。"..
  "摸牌阶段你额外摸X张牌（X为场上被废除装备栏的角色数，且至多为3）。",

  ["#ofl__cuizhen-invoke"] = "摧阵：弃置任意张装备牌，废除一名角色对应装备栏或废除等量角色的武器栏",
  ["ofl__cuizhen_1"] = "废除一名角色对应的装备栏",
  ["ofl__cuizhen_2"] = "废除等量角色的武器栏",
}

cuizhen:addAuxActiveSkill("#ofl__cuizhen_active", {
  min_card_num = 1,
  min_target_num = 1,
  interaction = UI.ComboBox { choices = { "ofl__cuizhen_1", "ofl__cuizhen_2" } },
  card_filter = function (self, player, to_select, selected)
    return Fk:getCardById(to_select).type == Card.TypeEquip and not player:prohibitDiscard(to_select)
  end,
  target_filter = function (self, player, to_select, selected, selected_cards)
    if self.interaction.data == "ofl__cuizhen_1" then
      return #selected == 0 and #to_select:getAvailableEquipSlots() > 0
    else
      return #selected < #selected_cards and #to_select:getAvailableEquipSlots(Card.SubtypeWeapon) > 0
    end
  end,
  feasible = function (self, player, selected, selected_cards, card)
    if #selected_cards > 0 then
      if self.interaction.data == "ofl__cuizhen_1" then
        return #selected == 1
      else
        return #selected == #selected_cards
      end
    end
  end,
})

cuizhen:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(cuizhen.name) and
      not player:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl__cuizhen_active",
      prompt = "#ofl__cuizhen-invoke",
    })
    if success and dat then
      room:sortByAction(dat.targets)
      event:setCostData(self, { cards = dat.cards, tos = dat.targets , choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.map(event:getCostData(self).cards, Util.Id2CardMapper)
    local tos = event:getCostData(self).tos or {}
    local choice = event:getCostData(self).choice
    room:throwCard(cards, cuizhen.name, player, player)
    for _, p in ipairs(tos) do
      if not p.dead then
        if choice == "ofl__cuizhen_1" then
          for _, card in ipairs(cards) do
            if #p:getAvailableEquipSlots(card.sub_type) > 0 then
              room:abortPlayerArea(p, Util.convertSubtypeAndEquipSlot(card.sub_type))
            end
          end
        else
          if #p:getAvailableEquipSlots(Card.SubtypeWeapon) > 0 then
            room:abortPlayerArea(p, Player.WeaponSlot)
          end
        end
      end
    end
  end,
})

cuizhen:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(cuizhen.name) and
      table.find(player.room.alive_players, function (p)
        return table.find(p.sealedSlots, function (slot)
          return slot ~= Player.HandSlot and slot ~= Player.JudgeSlot
        end) ~= nil
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local n = 0
    for _, p in ipairs(player.room.alive_players) do
      if table.find(p.sealedSlots, function (slot)
        return slot ~= Player.HandSlot and slot ~= Player.JudgeSlot
      end) then
        n = n + 1
      end
    end
    data.n = data.n + math.min(n, 3)
  end,
})

return cuizhen
