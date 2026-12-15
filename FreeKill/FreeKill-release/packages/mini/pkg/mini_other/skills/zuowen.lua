
local zuowen = fk.CreateSkill {
  name = "mini__zuowen",
}

Fk:loadTranslationTable{
  ["mini__zuowen"] = "作文",
  [":mini__zuowen"] = "结束阶段，若你拥有至少三张牌名不同的“文章”，你须弃置其中三张，摸两张牌并对一名其他角色造成1点伤害。",

  ["#mini__zuowen-choose"] = "作文：移去三张“文章”，摸两张牌，对一名其他角色造成1点伤害",
  ["#mini__zuowen-ask"] = "作文：移去三张“文章”，摸两张牌",
}

zuowen:addAuxActiveSkill("#mini__zuowen_active", {
  card_num = 3,
  min_target_num = 0,
  max_target_num = 1,
  expand_pile = function (self, player)
    return player:getPile("mini__wenzhang")
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return #selected < 3 and table.contains(player:getPile("mini__wenzhang"), to_select) and
      not table.find(selected, function (id)
        return Fk:getCardById(id).trueName == Fk:getCardById(to_select).trueName
      end)
  end,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  feasible = function (self, player, selected, selected_cards, card)
    if #selected_cards == 3 then
      if #Fk:currentRoom().alive_players > 1 then
        return #selected == 1
      else
        return #selected == 0
      end
    end
  end,
})

zuowen:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(zuowen.name) and player.phase == Player.Finish then
      local names = {}
      for _, id in ipairs(player:getPile("mini__wenzhang")) do
        table.insertIfNeed(names, Fk:getCardById(id).trueName)
        if #names == 3 then
          break
        end
      end
      return #names >= 3
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mini__zuowen_active",
      prompt = #room.alive_players > 1 and "#mini__zuowen-choose" or "#mini__zuowen-ask",
      cancelable = false,
    })
    if not (success and dat) then
      dat = {}
      if #room.alive_players > 1 then
        dat.targets = { room:getOtherPlayers(player, false)[1] }
      end
      local names = {}
      dat.cards = {}
      for _, id in ipairs(player:getPile("mini__wenzhang")) do
        if table.insertIfNeed(names, Fk:getCardById(id).trueName) then
          table.insert(dat.cards, id)
          if #names == 3 then
            break
          end
        end
      end
    end
    room:moveCardTo(dat.cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, zuowen.name, nil, true, player)
    if not player.dead then
      player:drawCards(2, zuowen.name)
    end
    if dat.targets[1] and not dat.targets[1].dead then
      room:damage{
        from = player,
        to = dat.targets[1],
        damage = 1,
        skillName = zuowen.name,
      }
    end
  end
})

return zuowen
