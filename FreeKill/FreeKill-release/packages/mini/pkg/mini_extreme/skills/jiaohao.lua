local jiaohao = fk.CreateSkill {
  name = "mini__jiaohao"
}

Fk:loadTranslationTable{
  ["mini__jiaohao"] = "骄豪",
  [":mini__jiaohao"] = "出牌阶段限一次，你可以与一名与你手牌数之差不大于3的其他角色同时展示一张手牌，重复此流程，直到展示牌"..
  "类别相同或有角色展示了所有手牌。然后你弃置其未展示的手牌，并获得其中的非基本牌。",

  ["#mini__jiaohao"] = "骄豪：与一名角色同时展示一张手牌，重复此流程，然后弃置其未展示手牌",
  ["#mini__jiaohao-show"] = "骄豪：与 %dest 重复展示一张手牌，直到双方展示牌类别相同或展示了所有手牌",

  ["$mini__jiaohao1"] = "便是吾兄亲至，也需依礼而行，汝等意欲如何？",
  ["$mini__jiaohao2"] = "此皆吾之士卒，岂能从汝之军法？",
}

jiaohao:addEffect("active", {
  anim_type = "control",
  prompt = "#mini__jiaohao",
  can_use = function(self, player)
    return player:usedSkillTimes(jiaohao.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and player ~= to_select and not to_select:isKongcheng() and
      math.abs(player:getHandcardNum() - to_select:getHandcardNum()) < 4
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards1, cards2 = {}, {}
    while not player:isKongcheng() and not target:isKongcheng() do
      local req = Request:new({ player, target }, "AskForUseActiveSkill")
      req.focus_text = jiaohao.name
      req.focus_players = { player, target }
      local ids1 = table.filter(player:getCardIds("h"), function (id)
        return not table.contains(cards1, id)
      end)
      local ids2 = table.filter(target:getCardIds("h"), function (id)
        return not table.contains(cards2, id)
      end)
      local data1 = {
        "choose_cards_skill",
        "#mini__jiaohao-show::"..target.id,
        false,
        {
          num = 1,
          min_num = 1,
          include_equip = false,
          skillName = jiaohao.name,
          pattern = tostring(Exppattern{ id = ids1 }),
        },
      }
      local data2 = {
        "choose_cards_skill",
        "#mini__jiaohao-show::"..player.id,
        false,
        {
          num = 1,
          min_num = 1,
          include_equip = false,
          skillName = jiaohao.name,
          pattern = tostring(Exppattern{ id = ids2 }),
        },
      }
      req:setData(player, data1)
      req:setData(target, data2)
      req:setDefaultReply(player, { ids1[1] })
      req:setDefaultReply(target, { ids2[1] })
      req:ask()

      local id1, id2 = req:getResult(player), req:getResult(target)
      if id1 ~= "" then
        if id1.card then
          id1 = id1.card.subcards[1]
        else
          id1 = ids1[1]
        end
      end
      if id2 ~= "" then
        if id2.card then
          id2 = id2.card.subcards[1]
        else
          id2 = ids2[1]
        end
      end
      table.insert(cards1, id1)
      table.insert(cards2, id2)
      local yes = Fk:getCardById(id1).type == Fk:getCardById(id2).type
      player:showCards(id1)
      if table.contains(target:getCardIds("h"), id2) then
        target:showCards(id2)
      else
        room:showCards(id2, nil, target)
      end
      room:delay(2000)
      if not yes then
        yes = table.every(player:getCardIds("h"), function (id)
          return table.contains(cards1, id)
        end)
        if not yes then
          yes = table.every(target:getCardIds("h"), function (id)
            return table.contains(cards2, id)
          end)
        end
      end
      if yes then
        break
      end
    end
    local cards = table.filter(target:getCardIds("h"), function (id)
      return not table.contains(cards2, id)
    end)
    if #cards > 0 then
      room:throwCard(cards, jiaohao.name, target, player)
      if player.dead then return end
      cards = table.filter(cards, function (id)
        return Fk:getCardById(id).type ~= Card.TypeBasic and table.contains(room.discard_pile, id)
      end)
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, jiaohao.name, nil, true, player)
      end
    end
  end,
})

return jiaohao
