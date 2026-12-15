
local weipo = fk.CreateSkill{
  name = "ol__weipo",
  max_branches_use_time = {
    ["basic"] = {
      [Player.HistoryTurn] = 1,
    },
    ["trick"] = {
      [Player.HistoryTurn] = 1,
    },
    ["equip"] = {
      [Player.HistoryTurn] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["ol__weipo"] = "威迫",
  [":ol__weipo"] = "每回合每个类型限一次，当你使用手牌中一个类型最后一张牌时，你可以令一名角色执行一项："..
  "1.其获得场上所有“诱”，然后你对其造成1点伤害；2.令其将X+2张牌放置为“诱”（X为其有牌的区域数），然后你与其本回合不能使用当前的手牌。",

  ["#ol__weipo-choose"] = "威迫：你可以令一名角色执行一项",
  ["ol__weipo_damage"] = "其获得所有“诱”，你对其造成1点伤害",
  ["ol__weipo_put"] = "令其将牌置为“诱”，你与其本回合不能使用当前手牌",
  ["#ol__weipo-ask"] = "分机：请将%arg张牌置为“诱”",
  ["@@ol__weipo-turn"] = "禁用手牌",

  ["$ol__weipo1"] = "",
  ["$ol__weipo2"] = "",
}

weipo:addAuxActiveSkill("#ol__weipo_active", {
  card_num = 0,
  target_num = 1,
  interaction = function (self, player)
    local options = { "ol__weipo_put" }
    if
      table.find(Fk:currentRoom().alive_players, function (p)
        return #p:getPile("$fazheng_lure") > 0
      end)
    then
      table.insert(options, "ol__weipo_damage")
    end

    return UI.OptionBox {
      options = options,
      all_options = { "ol__weipo_damage", "ol__weipo_put" },
      direct_send = true,
    }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
})

weipo:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(weipo.name) and
      data:isUsingHandcard(player) and
      not table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id).type == data.card.type
      end) and
      weipo:withinBranchTimesLimit(player, data.card:getTypeString(), Player.HistoryTurn)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ol__weipo_active",
      prompt = "#ol__weipo-choose",
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction, history_branch = data.card:getTypeString() })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    if choice == "ol__weipo_damage" then
      local lure = {}
      for _, p in ipairs(room:getAlivePlayers()) do
        table.insertTable(lure, p:getPile("$fazheng_lure"))
      end

      if #lure > 0 then
        room:moveCardTo(lure, Card.PlayerHand, to, fk.ReasonPrey, weipo.name, nil, false, to)
        if to.dead then return end
      end
      room:damage{
        from = player,
        to = to,
        damage = 1,
        skillName = weipo.name,
      }
    else
      local n = 2
      for _, area in ipairs({ "h", "e", "j" }) do
        if #to:getCardIds(area) > 0 then
          n = n + 1
        end
      end
      local cards = room:askToCards(to, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = weipo.name,
        prompt = "#ol__weipo-ask:::"..n,
        cancelable = false,
      })
      if #cards > 0 then
        to:addToPile("$fazheng_lure", cards, false, weipo.name, to)
      end
      if not player:isKongcheng() then
        local mark = player:getTableMark("@@ol__weipo-turn")
        table.insertTableIfNeed(mark, player:getCardIds("h"))
        room:setPlayerMark(player, "@@ol__weipo-turn", mark)
      end
      if not to:isKongcheng() then
        local mark = to:getTableMark("@@ol__weipo-turn")
        table.insertTableIfNeed(mark, to:getCardIds("h"))
        room:setPlayerMark(to, "@@ol__weipo-turn", mark)
      end
    end
  end,
})

weipo:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player:getMark("@@ol__weipo-turn") ~= 0 and card then
      return table.find(Card:getIdList(card), function (id)
        return table.contains(player:getTableMark("@@ol__weipo-turn"), id) and table.contains(player:getCardIds("h"), id)
      end)
    end
  end,
})

return weipo
