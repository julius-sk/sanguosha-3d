
local muzhen = fk.CreateSkill{
  name = "ty__muzhen",
  max_branches_use_time = {
    ["basic"] = {
      [Player.HistoryPhase] = 1
    },
    ["trick"] = {
      [Player.HistoryPhase] = 1
    },
    ["equip"] = {
      [Player.HistoryPhase] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["ty__muzhen"] = "睦阵",
  [":ty__muzhen"] = "出牌阶段每种类型限一次，你可以将一种类型的至多三张牌交给一名其他角色，然后选择一项：<br>"..
  "1.令其弃置等量其他类型的牌，不足则全弃并展示手牌；<br>2.获得其场上等量的牌；<br>3.令其展示牌堆顶等量的牌，获得其中此类型的牌，你获得剩余的牌。",

  ["#ty__muzhen"] = "睦阵：将一种类型至多三张牌交给一名角色，然后选择一项",
  ["ty__muzhen_discard"] = "令其弃置%arg张非%arg2，不足则全弃并展示手牌",
  ["ty__muzhen_prey"] = "获得其场上%arg张牌",
  ["ty__muzhen_show"] = "展示牌堆顶%arg张牌，其获得其中的%arg2，你获得剩余牌",

  ["$ty__muzhen1"] = "既为袍泽，当全手足之恩。",
  ["$ty__muzhen2"] = "统御兵马，调和众心，诸君当同仇敌忾。",
}

muzhen:addEffect("active", {
  anim_type = "control",
  prompt = "#ty__muzhen",
  min_card_num = 1,
  max_card_num = 3,
  target_num = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected < 3 and
      muzhen:withinBranchTimesLimit(player, Fk:getCardById(to_select):getTypeString(), Player.HistoryPhase) and
      table.every(selected, function (id)
        return Fk:getCardById(id).type == Fk:getCardById(to_select).type
      end)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local n = #effect.cards
    local type = Fk:getCardById(effect.cards[1]):getTypeString()
    player:addSkillBranchUseHistory(muzhen.name, type, 1)
    room:moveCardTo(effect.cards, Player.Hand, target, fk.ReasonGive, muzhen.name, nil, false, player)
    if player.dead or target.dead then return end
    local all_choices = {
      "ty__muzhen_discard:::"..n..":"..type,
      "ty__muzhen_prey:::"..n,
      "ty__muzhen_show:::"..n..":"..type,
    }
    local choices = table.simpleClone(all_choices)
    if #target:getCardIds("ej") == 0 then
      table.remove(choices, 2)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = muzhen.name,
      all_choices = all_choices,
    })
    if choice:startsWith("ty__muzhen_discard") then
      local cards = room:askToDiscard(target, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = muzhen.name,
        cancelable = false,
        pattern = ".|.|.|.|.|^"..type,
      })
      if #cards < n and not target:isKongcheng() and not target.dead then
        target:showCards(target:getCardIds("h"))
      end
    elseif choice:startsWith("ty__muzhen_prey") then
      local cards = target:getCardIds("ej")
      if #cards > n then
        cards = room:askToChooseCards(player, {
          target = target,
          min = n,
          max = n,
          flag = "ej",
          skill_name = muzhen.name,
        })
      end
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, muzhen.name, nil, false, player)
    elseif choice:startsWith("ty__muzhen_show") then
      local cards = room:getNCards(n)
      room:showCards(cards)
      room:delay(1200)
      local cards1, cards2 = {}, {}
      for _, id in ipairs(cards) do
        if Fk:getCardById(id):getTypeString() == type then
          table.insert(cards1, id)
        else
          table.insert(cards2, id)
        end
      end
      if #cards1 > 0 then
        room:moveCardTo(cards1, Player.Hand, target, fk.ReasonJustMove, muzhen.name, nil, true, target)
      end
      if #cards2 > 0 and not player.dead then
        room:delay(1200)
        room:moveCardTo(cards2, Player.Hand, player, fk.ReasonJustMove, muzhen.name, nil, true, player)
      end
    end
  end,
})

return muzhen
