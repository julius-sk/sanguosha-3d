
local goude = fk.CreateSkill {
  name = "mini__goude",
}

Fk:loadTranslationTable{
  ["mini__goude"] = "购得",
  [":mini__goude"] = "出牌阶段开始时，你可以展示所有手牌并选择任意名场上有牌的其他角色，然后这些角色须选择1~X中的一个数字（X为其场上牌数）。"..
  "若如此做，本阶段你可以交给其中一名角色Y张牌，然后获得其场上的一张牌（Y为其选择的数字）。",

  ["#mini__goude-choose"] = "购得：展示所有手牌，选择任意名角色，本阶段你可以用牌购买其场上的牌",
  ["#mini__goude-choice"] = "购得：选择一个数字，%src 本阶段可以用此张数牌购买你场上的一张牌",
  ["#mini__goude"] = "购得：交给其他角色对应张数牌，获得其场上的一张牌",
  ["mini__goude_num"] = "%arg张",

  ["$mini__goude1"] = "若是少侠愿意卖给沙某，沙某必有重谢。",
  ["$mini__goude2"] = "少侠做生意真是太良心了，我现金支付。",
}

goude:addEffect("active", {
  anim_type = "support",
  prompt = "#mini__goude",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:getMark("mini__goude-phase") ~= 0
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    for _, v in pairs(player:getTableMark("mini__goude-phase")) do
      if #selected < v then
        return true
      end
    end
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and player:getTableMark("mini__goude-phase")[to_select] and
      #to_select:getCardIds("ej") > 0
  end,
  feasible = function (self, player, selected, selected_cards, card)
    return #selected == 1 and #selected_cards == player:getTableMark("mini__goude-phase")[selected[1]]
  end,
  target_tip = function (self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if selectable then
      return "mini__goude_num:::"..player:getTableMark("mini__goude-phase")[to_select]
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:moveCardTo(effect.cards, Card.PlayerHand, target, fk.ReasonGive, goude.name, nil, false, player)
    if not player.dead and #target:getCardIds("ej") > 0 then
      local id = room:askToChooseCard(player, {
        target = target,
        flag = "ej",
        skill_name = goude.name,
      })
      room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, goude.name, nil, false, player)
    end
  end,
})

goude:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(goude.name) and player.phase == Player.Play and
      not player:isKongcheng() and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return #p:getCardIds("ej") > 0
      end)
  end,
  on_cost = function (self,event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
        return #p:getCardIds("ej") > 0
      end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = #targets,
      targets = targets,
      skill_name = goude.name,
      prompt = "#mini__goude-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:showCards(player:getCardIds("h"))
    if player.dead then return end
    local tos = table.filter(event:getCostData(self).tos, function (p)
      return #p:getCardIds("ej") > 0
    end)
    if #tos == 0 then return end
    local choices = {}
    for _, p in ipairs(tos) do
      local c = {}
      local num = #p:getCardIds("ej")
      for i = 1, num do
        table.insert(c, tostring(i))
      end
      table.insert(choices, c)
    end
    local res = room:askToJointChoice(player, {
      players = tos,
      choices = choices,
      skill_name = goude.name,
      prompt = "#mini__goude-choice:"..player.id,
      cancelable = false,
    })
    local ret = {}
    for p, s in pairs(res) do
      ret[p] = tonumber(s)
    end
    room:setPlayerMark(player, "mini__goude-phase", ret)
  end,
})

return goude
