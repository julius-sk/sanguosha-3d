local zhengren = fk.CreateSkill {
  name = "mini__zhengren",
}

Fk:loadTranslationTable{
  ["mini__zhengren"] = "诤仁",
  [":mini__zhengren"] = "有角色受到过伤害的回合结束时，你可以选择一名非当前回合角色，然后选择本轮未选择过的一项令当前回合角色执行："..
  "1.交给你选择的角色两张牌；2.弃置两张牌，令你选择的角色摸等量的牌；3.用手牌中花色最多的牌交换你选择的角色手牌中花色最少的牌。",

  ["#mini__zhengren-choose"] = "诤仁：选择一名角色，令 %dest 对其执行一项",
  ["mini__zhengren1"] = "%dest交给其两张牌",
  ["mini__zhengren2"] = "%dest弃两张牌，其摸等量牌",
  ["mini__zhengren3"] = "%dest花色最多的手牌交换其花色最少的手牌",
  ["#mini__zhengren-give"] = "诤仁：请交给 %dest 两张牌",
  ["#mini__zhengren-discard"] = "诤仁：弃置两张牌，%dest 摸两张牌",

  ["$mini__zhengren1"] = "故明德之君，远度深惟，不革其仁政也。",
  ["$mini__zhengren2"] = "上失其道，民散久矣，绳以古刑，非其时矣。",
}

zhengren:addAuxActiveSkill("#mini__zhengren_active", {
  interaction = function(self, player)
    local choices, all_choices = {}, {}
    for i = 1, 3 do
      local choice = "mini__zhengren"..i.."::"..Fk:currentRoom():getCurrent().id
      table.insert(all_choices, choice)
      if not table.contains(player:getTableMark("mini__zhengren-round"), i) then
        table.insert(choices, choice)
      end
    end
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  card_num = 0,
  target_num = 1,
  target_filter = function (self, player, to_select, selected, selected_cards)
    if #selected == 0 and to_select ~= Fk:currentRoom():getCurrent() then
      if self.interaction.data[15] == "3" then
        return not (to_select:isKongcheng() and Fk:currentRoom():getCurrent():isKongcheng())
      end
      return true
    end
  end,
})

zhengren:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhengren.name) and
      #player.room.logic:getActualDamageEvents(1, Util.TrueFunc, Player.HistoryTurn) > 0 and
      not target:isNude() and #player.room:getOtherPlayers(target, false) > 0 and #player:getTableMark("mini__zhengren-round") < 3
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mini__zhengren_active",
      prompt = "#mini__zhengren-choose::"..target.id,
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice or 1
    choice = tonumber(choice[15])
    room:addTableMark(player, "mini__zhengren-round", choice)
    if choice == 1 then
      local cards = room:askToCards(target, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = zhengren.name,
        cancelable = false,
        prompt = "#mini__zhengren-give::"..to.id,
      })
      room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, zhengren.name, nil, false, target)
    elseif choice == 2 then
      local n = #room:askToDiscard(target, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = zhengren.name,
        prompt = "#mini__zhengren-discard::"..to.id,
        cancelable = false,
      })
      if not to.dead and n > 0 then
        to:drawCards(n, zhengren.name)
      end
    elseif choice == 3 then
      local mapper1, mapper2 = {}, {}
      for _, id in ipairs(target:getCardIds("h")) do
        local suit = Fk:getCardById(id):getSuitString()
        mapper1[suit] = mapper1[suit] or {}
        table.insert(mapper1[suit], id)
      end
      for _, id in ipairs(to:getCardIds("h")) do
        local suit = Fk:getCardById(id):getSuitString()
        mapper2[suit] = mapper2[suit] or {}
        table.insert(mapper2[suit], id)
      end
      local ids1, ids2 = {}, {}
      for _, ids in pairs(mapper1) do
        if #ids > #ids1 then
          ids1 = ids
        end
      end
      for _, ids in pairs(mapper2) do
        if #ids2 == 0 or #ids < #ids2 then
          ids2 = ids
        end
      end
      room:swapCards(player, {
        { target, ids1 },
        { to, ids2 },
      }, zhengren.name)
    end
  end,
})

return zhengren
