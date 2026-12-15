
local dengxian = fk.CreateSkill {
  name = "dengxian",
}

Fk:loadTranslationTable{
  ["dengxian"] = "登险",
  [":dengxian"] = "每轮每牌名限一次，每回合限一次，你可以将装备区里的一张牌当不计入次数的基本牌使用，此牌结算后，若："..
  "1.你已受伤，你获得目标角色的一张牌；2.目标角色未受伤，此技能本回合可发动次数+1。乘势：你随机获得并使用一张本回合不因使用进入弃牌堆的装备牌。",

  ["#dengxian"] = "登险：将装备区一张牌当基本牌使用（不计次数）",
  ["#dengxian-prey"] = "登险：获得 %dest 一张牌",
  ["#dengxian-use"] = "登险：请使用%arg",

  ["#dengxian1"] = "",
  ["#dengxian2"] = "",
}

dengxian:addEffect("viewas", {
  anim_type = "control",
  pattern = ".|.|.|.|.|basic",
  prompt = "#dengxian",
  interaction_helper = function (self, player, selected_cards, selected_targets, extra_data)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(dengxian.name, all_names, nil, player:getTableMark("dengxian-round"), { bypass_times = true })
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = function (self, player, card_name)
    return {
      max_num = 1,
      min_num = 1,
      pattern = ".|.|.|equip",
    }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or self.interaction.data == nil then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, dengxian.name, cards)
  end,
  before_use = function (self, player, use)
    use.extraUse = true
    player.room:addTableMark(player, "dengxian-round", use.card.trueName)
  end,
  after_use = function (self, player, use)
    if player.dead then return end
    local room = player.room
    local yes1, yes2 = player:isWounded(), false
    if #use.tos > 0  then
      yes2 = table.find(use.tos, function (p)
        return not p:isWounded()
      end) ~= nil
      if yes1 then
        for _, p in ipairs(use.tos) do
          if not p:isNude() then
            local id = room:askToChooseCard(player, {
              target = p,
              flag = "he",
              skill_name = dengxian.name,
              prompt = "#dengxian-prey::"..p.id,
            })
            if not table.contains(player:getCardIds("h"), id) then
              room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, dengxian.name, nil, false, player)
            end
            if player.dead then return end
          end
        end
      end
      if yes2 then
        room:addPlayerMark(player, "dengxian-turn", 1)
      end
    end
    if yes1 and yes2 then
      local cards = {}
      room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile and
            (move.moveReason ~= fk.ReasonUse or not room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)) then
            for _, info in ipairs(move.moveInfo) do
              if Fk:getCardById(info.cardId).type == Card.TypeEquip and
                table.contains(room.discard_pile, info.cardId) then
                table.insertIfNeed(cards, info.cardId)
              end
            end
          end
        end
      end, Player.HistoryTurn)
      if #cards > 0 then
        local id = room:tableRandomPick(cards)
        room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonJustMove, dengxian.name, nil, true, player)
        if table.contains(player:getCardIds("h"), id) then
          local card = Fk:getCardById(id)
          if card.type == Card.TypeEquip and player:canUse(card) then
            if player:canUseTo(card, player) then
              room:useCard{
                from = player,
                tos = { player },
                card = card,
              }
            else
              room:askToUseRealCard(player, {
                pattern = { id },
                skill_name = dengxian.name,
                prompt = "#dengxian-use:::"..card:toLogString(),
                cancelable = false,
              })
            end
          end
        end
      end
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(dengxian.name, Player.HistoryTurn) < 1 + player:getMark("dengxian-turn") and
      #player:getCardIds("e") > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:usedSkillTimes(dengxian.name, Player.HistoryTurn) < 1 + player:getMark("dengxian-turn") and
      #player:getCardIds("e") > 0
  end,
})

dengxian:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, dengxian.name)
  end,
})

return dengxian
