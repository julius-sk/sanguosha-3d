
local anxu = fk.CreateSkill {
  name = "wzzz__anxu",
}

Fk:loadTranslationTable{
  ["wzzz__anxu"] = "安恤",
  [":wzzz__anxu"] = "出牌阶段限一次，你可以令一名其他角色另一名其他角色的一张牌并展示之，"..
  "若其获得的是手牌且不为♠，你摸一张牌。",

  ["#wzzz__anxu"] = "安恤：选择两名角色，前者获得后者一张牌",

  ["$wzzz__anxu1"] = "朝廷烦忧，愿陛下宽心。",
  ["$wzzz__anxu2"] = "忧国恤民之事，望陛下不要劳累。",
}

anxu:addEffect("active", {
  anim_type = "control",
  prompt = "#wzzz__anxu",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 2,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 1 and to_select:isNude() then return false end
    return #selected < 2 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target1 = effect.tos[1]
    local target2 = effect.tos[2]
    local card = room:askToChooseCard(target1, {
      target = target2,
      flag = "he",
      skill_name = anxu.name,
    })
    local yes = table.contains(target2:getCardIds("h"), card) and Fk:getCardById(card).suit ~= Card.Spade
    room:moveCardTo(card, Card.PlayerHand, target1, fk.ReasonPrey, anxu.name, nil, false, target1)
    if yes and not player.dead then
      player:drawCards(1, anxu.name)
    end
  end,
})

return anxu