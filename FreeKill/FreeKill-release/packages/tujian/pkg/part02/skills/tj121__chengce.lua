-- General: 谋马谡 (tj121__moumasu) / Skill: 呈策 (tj121__chengce)
-- adapted from tenyear/pkg/tenyear_mou/skills/chengce.lua (FreeKill community package, GPL-3.0)

local tj121__chengce = fk.CreateSkill {
  name = "tj121__chengce",
}

Fk:loadTranslationTable{
  ["tj121__chengce"] = "呈策",
  [":tj121__chengce"] = "每轮开始时，你可观看牌堆顶两张牌并用任意张手牌替换其中等量牌，然后你令一名其他角色观看牌堆顶两张牌并获得其中一张。若其获得的牌为非伤害牌，你获得三张非伤害牌，其获得“心战”直到本轮结束；若其获得的牌为伤害牌，你获得三张伤害牌，其随机三张非伤害手牌视为【杀】直到本轮结束。",

  ["#tj121__chengce-invoke"] = "呈策：你可以观看牌堆顶两张牌并用任意张手牌替换其中等量牌",
  ["#tj121__chengce-choose"] = "呈策：令一名其他角色观看牌堆顶两张牌并获得其中一张",
  ["#tj121__chengce-prey"] = "呈策：获得其中一张牌，根据是否为伤害牌执行效果",

}

tj121__chengce:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj121__chengce.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj121__chengce.name,
      prompt = "#tj121__chengce-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local result = room:askToArrangeCards(player, {
      skill_name = tj121__chengce.name,
      card_map = {
        "pile_draw", room:getNCards(2),
        "$Hand", player:getCardIds("h"),
      },
      prompt = "#tj121__chengce-invoke",
      free_arrange = false,
    })
    local cards1 = table.filter(result[1], function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    local cards2 = table.filter(result[2], function (id)
      return table.contains(room.draw_pile, id)
    end)
    room:swapCardsWithPile(player, cards1, cards2, tj121__chengce.name, "Top")
    if player.dead or #room:getOtherPlayers(player, false) == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#tj121__chengce-choose",
      skill_name = tj121__chengce.name,
      cancelable = false,
    })[1]
    local card = room:askToChooseCard(to, {
      target = to,
      flag = { card_data = { { "pile_draw", room:getNCards(2) } } },
      skill_name = tj121__chengce.name,
      prompt = "#tj121__chengce-prey",
    })
    local yes = Fk:getCardById(card).is_damage_card
    room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonJustMove, tj121__chengce.name, nil, false, to)
    if yes then
      if not player.dead then
        local cards = table.filter(room.draw_pile, function (id)
          return Fk:getCardById(id).is_damage_card
        end)
        if #cards > 0 then
          room:moveCardTo(room:tableRandomPick(cards, 3), Card.PlayerHand, player, fk.ReasonJustMove, tj121__chengce.name, nil, false, player)
        end
      end
      if not to:isKongcheng() then
        local cards = table.filter(to:getCardIds("h"), function (id)
          return not Fk:getCardById(id).is_damage_card
        end)
        if #cards > 0 then
          cards = room:tableRandomPick(cards, 3)
          for _, id in ipairs(cards) do
            room:setCardMark(Fk:getCardById(id), "tj121__chengce-inhand-round", 1)
          end
          to:filterHandcards()
        end
      end
    else
      if not player.dead then
        local cards = table.filter(room.draw_pile, function (id)
          return not Fk:getCardById(id).is_damage_card
        end)
        if #cards > 0 then
          room:moveCardTo(room:tableRandomPick(cards, 3), Card.PlayerHand, player, fk.ReasonJustMove, tj121__chengce.name, nil, false, player)
        end
      end
      if not to.dead then
        room:handleAddLoseSkills(to, "tj121__xinzhan")
        room.logic:getCurrentEvent():findParent(GameEvent.Round, true):addCleaner(function()
          room:handleAddLoseSkills(to, "-tj121__xinzhan")
        end)
      end
    end
  end,
})

tj121__chengce:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player)
    return card:getMark("tj121__chengce-inhand-round") > 0 and table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", card.suit, card.number)
  end,
})

-- AI: always invoke (you get three cards either way); the other player (who also gains a card and a buff)
-- is a friend, else the enemy with the fewest hand cards. Card arranging uses the engine default.
tj121__chengce:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj121__chengce:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best, best_n = nil, 999
    for _, p in ipairs(targets) do
      if ai:isFriend(p) then return { p }, 1 end
      if p:getHandcardNum() < best_n then best, best_n = p, p:getHandcardNum() end
    end
    return { best or targets[1] }, 1
  end,
})

return tj121__chengce
