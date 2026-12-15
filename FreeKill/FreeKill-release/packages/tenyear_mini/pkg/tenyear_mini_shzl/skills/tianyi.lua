
local tianyi = fk.CreateSkill({
  name = "ty_m__tianyi",
})

Fk:loadTranslationTable{
  ["ty_m__tianyi"] = "天义",
  [":ty_m__tianyi"] = "出牌阶段限一次，你可以与一名角色拼点："..
  "若你赢，你获得弃牌堆中的一张【杀】，且直到回合结束，你可以多使用一张【杀】、使用【杀】无距离限制且可以多选择一个目标；"..
  "若你没赢，你获得双方的拼点牌，这些牌本回合不计入手牌上限，然后你不能使用【杀】直到回合结束。",

  ["#ty_m__tianyi"] = "天义：与一名角色拼点，若赢，获得一张【杀】且使用【杀】获得增益，若没赢，获得拼点牌且本回合不能使用【杀】",
  ["@@ty_m__tianyi-inhand-turn"] = "天义",

  ["$ty_m__tianyi1"] = "",
  ["$ty_m__tianyi2"] = "",
}

tianyi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ty_m__tianyi",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return not player:isKongcheng() and player:usedSkillTimes(tianyi.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local pindian = player:pindian({ target }, tianyi.name)
    if player.dead then return end
    if pindian.results[target].winner == player then
      room:addPlayerMark(player, "ty_m__tianyi_win-turn", 1)
      local card = room:getCardsFromPileByRule("slash", 1, "discardPile")
      if #card > 0 then
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, tianyi.name, nil, false, player)
      end
    else
      room:addPlayerMark(player, "ty_m__tianyi_lose-turn", 1)
      local cards = {}
      if pindian.fromCard then
        table.insert(cards, pindian.fromCard:getEffectiveId())
      end
      if pindian.results[target].toCard then
        table.insert(cards, pindian.results[target].toCard:getEffectiveId())
      end
      cards = table.filter(cards, function (id)
        return table.contains(room.discard_pile, id)
      end)
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, tianyi.name, nil, false, player, "@@ty_m__tianyi-inhand-turn")
      end
    end
  end,
})

tianyi:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card, to)
    if player:getMark("ty_m__tianyi_win-turn") > 0 and card and card.trueName == "slash" then
      return 1
    end
  end,
  bypass_distances =  function(self, player, skill, card, to)
    return player:getMark("ty_m__tianyi_win-turn") > 0 and card and card.trueName == "slash"
  end,
  extra_target_func = function(self, player, skill, card)
    if player:getMark("ty_m__tianyi_win-turn") > 0 and card and card.trueName == "slash" then
      return 1
    end
  end,
})

tianyi:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return player:getMark("ty_m__tianyi_lose-turn") > 0 and card.trueName == "slash"
  end,
})

tianyi:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark("@@ty_m__tianyi-inhand-turn") > 0
  end,
})

return tianyi
