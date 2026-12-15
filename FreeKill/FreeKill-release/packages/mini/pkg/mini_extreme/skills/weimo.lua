local weimo = fk.CreateSkill {
  name = "mini__weimo",
  derived_piles = "$mini__weimo",
  max_branches_use_time = {
    ["mini__weimo1"] = {
      [Player.HistoryTurn] = 2,
      [Player.HistoryRound] = 4,
    },
  },
}

Fk:loadTranslationTable{
  ["mini__weimo"] = "帷谟",
  [":mini__weimo"] = "游戏开始时，你摸游戏人数（至多为三）张牌，然后将等量张牌置于你的武将牌上，称为“帷谟”牌。"..
  "当“帷谟”牌或你的手牌数变化后，若两者数量相同：1.你摸一张牌（每回合至多摸两张，每轮至多摸四张）；2.若此时为你的回合内，你可获得一张“帷谟”牌。",

  ["$mini__weimo"] = "帷谟",
  ["#mini__weimo-ask"] = "帷谟：请将%arg张手牌置为“帷谟”",
  ["#mini__weimo-prey"] = "帷谟：可获得一张“帷谟”牌",

  ["$mini__weimo1"] = "战局变化万端，皆在帷幄之中。",
  ["$mini__weimo2"] = "战虽胜，然庙算不胜，犹未胜也。",
}

weimo:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(weimo.name) and
      player:getHandcardNum() == #player:getPile("$mini__weimo") and
      ((player.room:getCurrent() == player and not player:isKongcheng()) or
      (weimo:withinBranchTimesLimit(player, "mini__weimo1") and weimo:withinBranchTimesLimit(player, "mini__weimo1", Player.HistoryRound))) then
      for _, move in ipairs(data) do
        if move.to == player and (move.toArea == Card.PlayerHand or move.specialName == "$mini__weimo") then
          return true
        elseif move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromSpecialName == "$mini__weimo" then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if weimo:withinBranchTimesLimit(player, "mini__weimo1") and weimo:withinBranchTimesLimit(player, "mini__weimo1", Player.HistoryRound) then
      player:addSkillBranchUseHistory(weimo.name, "mini__weimo1", 1)
      player:drawCards(1, weimo.name)
    end
    if not player.dead and room:getCurrent() == player and #player:getPile("$mini__weimo") > 0 then
      local card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = weimo.name,
        cancelable = true,
        pattern = ".|.|.|$mini__weimo",
        prompt = "#mini__weimo-prey",
        expand_pile = "$mini__weimo",
      })
      if #card > 0 then
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, weimo.name, nil, false, player)
      end
    end
  end,
})

weimo:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(weimo.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local num = math.min(3, #room.players)
    player:drawCards(num, weimo.name)
    if player.dead or player:isKongcheng() or not player:hasSkill(weimo.name, true) then return end
    local cards = room:askToCards(player, {
      min_num = num,
      max_num = num,
      include_equip = false,
      skill_name = weimo.name,
      cancelable = false,
      prompt = "#mini__weimo-ask:::"..num,
    })
    if #cards > 0 then
      player:addToPile("$mini__weimo", cards, false, weimo.name, player)
    end
  end,
})

return weimo
