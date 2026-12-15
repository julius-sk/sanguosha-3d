local zhiheng = fk.CreateSkill({
  name = "mini_mou__zhiheng",
})

Fk:loadTranslationTable{
  ["mini_mou__zhiheng"] = "制衡",
  [":mini_mou__zhiheng"] = "出牌阶段限一次，你可以弃置任意张牌，然后摸等量的牌。若你弃置了所有手牌，则额外摸X+1张牌（X为你的“业”标记数）。",

  ["$mini_mou__zhiheng1"] = "朕怀素定之谋，则下无趋向之惑。",
  ["$mini_mou__zhiheng2"] = "举朝公论，则吴盛可期。",
}

zhiheng:addEffect("active", {
  anim_type = "drawcard",
  min_card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(zhiheng.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return not player:prohibitDiscard(Fk:getCardById(to_select))
  end,
  on_use = function(self, room, effect)
    local from = effect.from
    local hand = from:getCardIds("h")
    local more = #hand > 0
    for _, id in ipairs(hand) do
      if not table.contains(effect.cards, id) then
        more = false
        break
      end
    end
    local num1 = from:getMark("@mini_mou__tongye")
    room:throwCard(effect.cards, zhiheng.name, from, from)
    room:drawCards(from, #effect.cards + (more and 1 + num1 or 0), zhiheng.name)
  end
})

return zhiheng
