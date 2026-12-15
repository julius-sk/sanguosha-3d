
local gushi = fk.CreateSkill{
  name = "gushi",
  tags = { Skill.Compulsory },
  max_branches_use_time = {
    ["h"] = {
      [Player.HistoryTurn] = 1,
    },
    ["e"] = {
      [Player.HistoryTurn] = 1,
    },
    ["j"] = {
      [Player.HistoryTurn] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["gushi"] = "固势",
  [":gushi"] = "锁定技，每回合每区域限一次，你失去一个区域里的最后一张牌后，选择一项："..
  "1.获得一张伤害牌（使用时无次数限制）；2.用等量牌替换一名角色“摧先”牌中的伤害牌。",

  ["#gushi-choice"] = "固势：请选择一项",
  ["gushi_prey"] = "获得伤害牌",
  ["gushi_exchange"] = "替换“摧先”牌",
  ["@@gushi-inhand"] = "固势",
  ["#gushi-choose"] = "固势：选择一名角色，用等量牌替换其“摧先”牌中的伤害牌",
  ["#gushi-ask"] = "固势：用等量牌替换其中的伤害牌",

  ["$gushi1"] = "",
  ["$gushi2"] = "",
}

Fk:addPoxiMethod{
  name = gushi.name,
  prompt = "#gushi-ask",
  card_filter = function(to_select, selected, data)
    if table.contains(data[1][2], to_select) then
      return Fk:getCardById(to_select).damage_type ~= nil
    else
      return true
    end
  end,
  feasible = function(selected, data)
    if #selected > 0 and #selected % 2 == 0 then
      local n1, n2 = 0, 0
      for _, id in ipairs(selected) do
        if table.contains(data[1][2], id) then
          n1 = n1 + 1
        else
          n2 = n2 + 1
        end
      end
      return n1 == n2
    end
  end,
  default_choice = function (data, extra_data)
    local id
    for _, c in ipairs(data[1][2]) do
      if Fk:getCardById(c).damage_type ~= nil then
        id = c
        break
      end
    end
    return { id, data[2][2][1] }
  end,
}
gushi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  trigger_times = function (self, event, target, player, data)
    local areas = {}
    if player:hasSkill(gushi.name) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand and player:isKongcheng() and
              gushi:withinBranchTimesLimit(player, "h", Player.HistoryTurn) then
              table.insertIfNeed(areas, "h")
            elseif info.fromArea == Card.PlayerEquip and #player:getCardIds("e") == 0 and
              gushi:withinBranchTimesLimit(player, "e", Player.HistoryTurn) then
              table.insertIfNeed(areas, "e")
            elseif info.fromArea == Card.PlayerJudge and #player:getCardIds("j") == 0 and
              gushi:withinBranchTimesLimit(player, "j", Player.HistoryTurn) then
              table.insertIfNeed(areas, "j")
            end
          end
        end
      end
    end
    return #areas
  end,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(gushi.name) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand and player:isKongcheng() and
              gushi:withinBranchTimesLimit(player, "h", Player.HistoryTurn)) or
              (info.fromArea == Card.PlayerEquip and #player:getCardIds("e") == 0 and
              gushi:withinBranchTimesLimit(player, "e", Player.HistoryTurn)) or
              (info.fromArea == Card.PlayerJudge and #player:getCardIds("j") == 0 and
              gushi:withinBranchTimesLimit(player, "j", Player.HistoryTurn)) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and player:isKongcheng() and
            gushi:withinBranchTimesLimit(player, "h", Player.HistoryTurn) then
            event:setCostData(self, { history_branch = "h" })
            return true
          elseif info.fromArea == Card.PlayerEquip and #player:getCardIds("e") == 0 and
            gushi:withinBranchTimesLimit(player, "e", Player.HistoryTurn) then
            event:setCostData(self, { history_branch = "e" })
            return true
          elseif info.fromArea == Card.PlayerJudge and #player:getCardIds("j") == 0 and
            gushi:withinBranchTimesLimit(player, "j", Player.HistoryTurn) then
            event:setCostData(self, { history_branch = "j" })
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return table.find(p:getPile("cuixian"), function (id)
        return Fk:getCardById(id).damage_type ~= nil
      end) ~= nil
    end)
    local choices = { "gushi_prey" }
    if #targets > 0 and not player:isNude() then
      table.insert(choices, "gushi_exchange")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = gushi.name,
      prompt = "#gushi-choice",
    })
    if choice == "gushi_prey" then
      local cards = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).damage_type ~= nil
      end)
      if #cards > 0 then
        cards = room:tableRandomPick(cards)
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, gushi.name, nil, false, player, "@@gushi-inhand")
      end
    else
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = gushi.name,
        prompt = "#gushi-choose",
        cancelable = false,
      })[1]
      local card_data = {}
      table.insert(card_data, { "cuixian", to:getPile("cuixian") })
      table.insert(card_data, { player:toLogString(), player:getCardIds("he") })
      local result = room:askToPoxi(player, {
        poxi_type = gushi.name,
        data = card_data,
        cancelable = false,
      })
      local cards1, cards2 = {}, {}
      for _, id in ipairs(result) do
        if table.contains(to:getPile("cuixian"), id) then
          table.insert(cards1, id)
        else
          table.insert(cards2, id)
        end
      end
      local moves = {}
      table.insert(moves, {
        ids = cards2,
        from = player,
        to = to,
        toArea = Card.PlayerSpecial,
        specialName = "cuixian",
        moveReason = fk.ReasonJustMove,
        skillName = gushi.name,
        moveVisible = true,
      })
      table.insert(moves, {
        ids = cards1,
        from = to,
        fromSpecialName = "cuixian",
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonJustMove,
        skillName = gushi.name,
        moveVisible = true,
      })
      room:moveCards(table.unpack(moves))
    end
  end,
})

gushi:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and card:getMark("@@gushi-inhand") > 0
  end,
})

return gushi
