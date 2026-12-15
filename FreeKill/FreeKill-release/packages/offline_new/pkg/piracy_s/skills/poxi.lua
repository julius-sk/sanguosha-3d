
local poxi = fk.CreateSkill {
  name = "ofl__poxi",
}

Fk:loadTranslationTable{
  ["ofl__poxi"] = "魄袭",
  [":ofl__poxi"] = "出牌阶段限一次，你可以观看一名其他角色的手牌，然后你可以弃置你与其共计四张手牌，"..
  "根据你弃置的牌数：没有，你减1点体力上限；一张牌，你结束此阶段且本回合手牌上限-1；三张牌，你回复1点体力；四张牌，你摸四张牌。",

  ["#ofl__poxi"] = "魄袭：选择一名有手牌的其他角色，并可弃置你与其共计四张手牌",
  ["#ofl__poxi-ask"] = "魄袭：弃置双方共计四张手牌",

  ["$ofl__poxi1"] = "劲开力牧神弓，矢辟三江之水！",
  ["$ofl__poxi2"] = "闻铃千乘铩羽，鸦啼万军胆寒！",
}

Fk:addPoxiMethod{
  name = poxi.name,
  prompt = "#ofl__poxi-ask",
  card_filter = function(to_select, selected, data)
    return #selected < 4 and not Self:prohibitDiscard(to_select)
  end,
  feasible = function(selected)
    return #selected == 4
  end,
}

poxi:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl__poxi",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(poxi.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local player_hands = player:getCardIds("h")
    local target_hands = target:getCardIds("h")
    local cards = room:askToPoxi(player, {
      poxi_type = poxi.name,
      data = {
        { player:toLogString(), player_hands },
        { target:toLogString(), target_hands },
      },
      cancelable = true,
    })
    if #cards == 0 then return end
    local cards1 = table.filter(cards, function(id) return table.contains(player_hands, id) end)
    local cards2 = table.filter(cards, function(id) return table.contains(target_hands, id) end)
    local moveInfos = {}
    if #cards1 > 0 then
      table.insert(moveInfos, {
        from = player,
        ids = cards1,
        toArea = Card.DiscardPile,
        moveReason = fk.ReasonDiscard,
        proposer = effect.from,
        skillName = poxi.name,
      })
    end
    if #cards2 > 0 then
      table.insert(moveInfos, {
        from = target,
        ids = cards2,
        toArea = Card.DiscardPile,
        moveReason = fk.ReasonDiscard,
        proposer = effect.from,
        skillName = poxi.name,
      })
    end
    room:moveCards(table.unpack(moveInfos))
    if player.dead then return end

    if #cards1 == 0 then
      room:changeMaxHp(player, -1)
    elseif #cards1 == 3 and player:isWounded() then
      room:recover({
        who = player,
        num = 1,
        recoverBy = player,
        skillName = poxi.name
      })
    elseif #cards1 == 1 then
      room:addPlayerMark(player, MarkEnum.MinusMaxCardsInTurn)
      player:endPlayPhase()
    elseif #cards1 == 4 then
      player:drawCards(4, poxi.name)
    end
  end,
})

return poxi
