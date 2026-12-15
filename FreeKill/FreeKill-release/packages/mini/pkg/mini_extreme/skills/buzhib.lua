local buzhib = fk.CreateSkill {
  name = "mini__buzhib",
}

Fk:loadTranslationTable{
  ["mini__buzhib"] = "不忮",
  [":mini__buzhib"] = "出牌阶段限一次，你可以选择一名装备区牌数不大于你的角色，令其使用另一名你指定的角色装备区内至多X张牌，"..
  "然后本回合你减少等量的手牌上限（X为你当前手牌上限）。",

  ["#mini__buzhib0"] = "不忮：选择两名角色，前者可以使用后者装备区内的牌",
  ["#mini__buzhib1"] = "不忮：再选择一名角色，令 %src 可以使用其装备区内的牌",
  ["#mini__buzhib2"] = "不忮：令 %src 可以使用 %dest 装备区内的牌",
  ["#mini__buzhib-use"] = "不忮：你可以使用 %dest 的装备（还剩%arg张）",
}

buzhib:addEffect("active", {
  anim_type = "control",
  prompt = function (self, player, selected_cards, selected_targets)
    if #selected_targets == 0 then
      return "#mini__buzhib0"
    elseif #selected_targets == 1 then
      return "#mini__buzhib1:"..selected_targets[1].id
    elseif #selected_targets == 2 then
      return "#mini__buzhib2:"..selected_targets[1].id..":"..selected_targets[2].id
    end
  end,
  card_num = 0,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(buzhib.name, Player.HistoryPhase) == 0 and
      player:getMaxCards() > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    if #selected < 2 then
      if #selected == 0 then
        return #to_select:getCardIds("e") <= #player:getCardIds("e")
      elseif #selected == 1 then
        return #to_select:getCardIds("e") > 0
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target1, target2 = effect.tos[1], effect.tos[2]
    local n, max = 0, player:getMaxCards()
    while not target1.dead and #target2:getCardIds("e") > 0 do
      local cards = target2:getCardIds("e")
      local use = room:askToUseRealCard(target1, {
        pattern = cards,
        skill_name = buzhib.name,
        prompt = "#mini__buzhib-use::"..target2.id..":"..(max - n),
        cancelable = true,
        extra_data = {
          expand_pile = cards,
        }
      })
      if use then
        n = n + 1
        if n >= max then
          break
        end
      else
        break
      end
    end
    if not player.dead then
      room:addPlayerMark(player, MarkEnum.MinusMaxCardsInTurn, n)
    end
  end,
})

return buzhib
