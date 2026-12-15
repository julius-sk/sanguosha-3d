
local chuli = fk.CreateSkill{
  name = "wzzz__chuli",
  dynamic_desc = function (self, player, lang)
    if player:getMark("wzzz__jishi") == self.name then
      return "wzzz__chuli_limited"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__chuli"] = "除疠",
  [":wzzz__chuli"] = "出牌阶段限一次，若你有牌，你可以选择任意名势力各不相同的其他角色（至少一名），弃置你与这些角色各一张牌，"..
  "然后以此法失去♠牌的角色各摸一张牌。",

  [":wzzz__chuli_limited"] = "限定技，出牌阶段，若你有牌，你可以选择任意名势力各不相同的其他角色（至少一名），弃置你与这些角色各一张牌，"..
  "然后以此法失去♠牌的角色各摸一张牌。",

  ["$wzzz__chuli1"] = "病去，如抽丝。",
  ["$wzzz__chuli2"] = "病入膏肓，需下猛药。",
}

chuli:addEffect("active", {
  mute = true,
  card_num = 0,
  min_target_num = 1,
  prompt = "#chuli",
  can_use = function(self, player)
    if not player:isNude() then
      if player:getMark("wzzz__jishi") == chuli.name then
        return player:usedSkillTimes(chuli.name, Player.HistoryGame) == 0
      else
        return player:usedSkillTimes(chuli.name, Player.HistoryPhase) == 0
      end
    end
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return to_select ~= player and not to_select:isNude() and
      table.every(selected, function(p)
        return p.kingdom ~= to_select.kingdom
      end)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:broadcastSkillInvoke(chuli.name)
    if player:getMark("wzzz__jishi") == chuli.name then
      room:notifySkillInvoked(player, chuli.name, "big")
    else
      room:notifySkillInvoked(player, chuli.name, "control")
    end
    room:sortByAction(effect.tos)
    table.insert(effect.tos, 1, effect.from)
    local draw = {}
    for _, target in ipairs(effect.tos) do
      if player.dead then break end
      if not target:isNude() then
        local cards = {}
        if target == player then
          cards = room:askToDiscard(player, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = chuli.name,
            cancelable = false,
            skip = true,
          })
        else
          local card = room:askToChooseCard(player, {
            target = target,
            flag = "he",
            skill_name = chuli.name,
            prompt = "#chuli-discard::"..target.id,
          })
          cards = { card }
        end
        if #cards > 0 then
          room:throwCard(cards, chuli.name, target, player)
          if Fk:getCardById(cards[1]).suit == Card.Spade then
            table.insert(draw, target)
          end
        end
      end
    end
    for _, p in ipairs(draw) do
      if not p.dead then
        p:drawCards(1, chuli.name)
      end
    end
  end,
})

return chuli
