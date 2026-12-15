
local jixu = fk.CreateSkill{
  name = "ol__jixu",
  max_branches_use_time = {
    ["exchange"] = {
      [Player.HistoryTurn] = 1
    },
    ["duel"] = {
      [Player.HistoryTurn] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["ol__jixu"] = "击虚",
  [":ol__jixu"] = "每回合各限一次，你使用伤害牌时，你可以观看一个目标的手牌并可以用一张手牌交换其中一张牌，若交换牌中有能响应该伤害牌的牌，"..
  "你摸两张牌；你使用伤害牌后，若造成了伤害，你可以将任意张牌当【决斗】对等量角色使用。",

  ["#ol__jixu-choose"] = "击虚：你可以观看一名目标的手牌，用一张手牌交换其中一张牌",
  ["#ol__jixu-exchange"] = "击虚：用一张手牌交换其中一张牌，若能响应使用的牌则摸两张牌",
  ["#ol__jixu-duel"] = "击虚：你可以将任意张牌当【决斗】对等量角色使用",

  ["$ol__jixu1"] = "",
  ["$ol__jixu2"] = "",
}

Fk:addPoxiMethod{
  name = jixu.name,
  prompt = "#ol__jixu-exchange",
  card_filter = function(to_select, selected, data)
    if #selected < 2 then
      if #selected == 0 then
        return true
      else
        if table.contains(data[1][2], selected[1]) then
          return table.contains(data[2][2], to_select)
        else
          return table.contains(data[1][2], to_select)
        end
      end
    end
  end,
  feasible = function(selected)
    return #selected == 2
  end,
}

jixu:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(jixu.name) and
      data.card.is_damage_card and jixu:withinBranchTimesLimit(player, "exchange", Player.HistoryTurn) and
      table.find(data.tos, function (p)
        return not p:isKongcheng()
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data.tos, function (p)
      return not p:isKongcheng()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = jixu.name,
      prompt = "#ol__jixu-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to, history_branch = "exchange" })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local result = room:askToPoxi(player, {
      poxi_type = jixu.name,
      data = {
        { to:toLogString(), to:getCardIds("h") },
        { player:toLogString(), player:getCardIds("h") },
      },
      cancelable = true,
    })
    if #result ~= 2 then return end
    local id1, id2 = result[1], result[2]
    if table.contains(player:getCardIds("h"), result[2]) then
      id1, id2 = result[2], result[1]
    end
    local yes = false
    for _, id in ipairs(result) do  --FIXME: 应该不是如此
      local name = Fk:getCardById(id).trueName
      if data.card.trueName == "slash" then
        if name == "jink" then
          yes = true
          break
        end
      elseif data.card:isCommonTrick() then
        if name == "nullification" then
          yes = true
          break
        elseif name == "slash" then
          if table.contains({ "collateral", "duel", "savage_assault" }, data.card.trueName) then
            yes = true
            break
          end
        elseif name == "jink" then
          if data.card.trueName == "archery_attack" then
            yes = true
            break
          end
        end
        --火攻？
      end
    end
    room:swapCards(player, {
      { player, { id1 } },
      { to, { id2 } }
    }, jixu.name)
    if yes and not player.dead then
      player:drawCards(2, jixu.name)
    end
  end,
})

jixu:addAuxActiveSkill("#ol__jixu_active", {
  min_card_num = 1,
  min_target_num = 1,
  expand_pile = function (self, player)
    return player:getHandlyIds(false)
  end,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    return #selected_cards > 0 and #selected < #selected_cards and
      player:canUseTo(Fk:cloneCard("duel", nil, nil, jixu.name, selected_cards), to_select)
  end,
  feasible = function (self, player, selected, selected_cards, card)
    return #selected == #selected_cards and #selected > 0 and
      table.every(selected, function (p)
        return player:canUseTo(Fk:cloneCard("duel", nil, nil, jixu.name, selected_cards), p)
      end)
  end,
})

jixu:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jixu.name) and
      data.card.is_damage_card and data.damageDealt and jixu:withinBranchTimesLimit(player, "duel", Player.HistoryTurn) and
      (not player:isNude() or #player:getHandlyIds() > 0) and
      player:canUse(Fk:cloneCard("duel", nil, nil, jixu.name))
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ol__jixu_active",
      prompt = "#ol__jixu-duel",
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, cards = dat.cards, history_branch = "duel" })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useVirtualCard("duel", event:getCostData(self).cards, player, event:getCostData(self).tos, jixu.name)
  end,
})

return jixu
