
local zhenliang = fk.CreateSkill {
  name = "ty_m__zhenliang",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["ty_m__zhenliang"] = "贞良",
  [":ty_m__zhenliang"] = "转换技，"..
  "阳：出牌阶段限一次，你可以选择攻击范围内的一名其他角色，弃置一张与“任”颜色相同的牌，对其造成1点伤害并随机弃置其一张装备区里的牌；" ..
  "阴：你的回合外，当你失去的牌进入弃牌堆时，若此牌与“任”类别相同，你可以令一名角色摸两张牌。",

  [":ty_m__zhenliang_yang"] = "转换技，"..
  "<font color=\"#E0DB2F\">阳：出牌阶段限一次，你可以选择攻击范围内的一名其他角色，弃置一张与“任”颜色相同的牌，"..
  "对其造成1点伤害并随机弃置其一张装备区里的牌；</font>" ..
  "阴：你的回合外，当你失去的牌进入弃牌堆时，若此牌与“任”类别相同，你可以令一名角色摸两张牌。",
  [":ty_m__zhenliang_yin"] = "转换技，阳：出牌阶段限一次，你可以选择攻击范围内的一名其他角色，弃置一张与“任”颜色相同的牌，"..
  "对其造成1点伤害并随机弃置其一张装备区里的牌；" ..
  "<font color=\"#E0DB2F\">阴：你的回合外，当你失去的牌进入弃牌堆时，若此牌与“任”类别相同，你可以令一名角色摸两张牌。</font>",

  ["#ty_m__zhenliang"] = "贞良：弃一张“任”颜色的牌，对一名角色造成1点伤害并随机弃置其一张装备",
  ["#ty_m__zhenliang-choose"] = "贞良：你可以令一名角色摸两张牌",

  ["$ty_m__zhenliang1"] = "贞洁贤良，吾之本心。",
  ["$ty_m__zhenliang2"] = "风霜以别草木之性，危乱而见贞良之节。",
}

zhenliang:addEffect("active", {
  prompt = "#ty_m__zhenliang",
  anim_type = "switch",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(zhenliang.name, Player.HistoryPhase) == 0 and
      player:getSwitchSkillState(zhenliang.name) == fk.SwitchYang and
      #player:getPile("luzhi_duty") > 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select) and
      table.find(player:getPile("luzhi_duty"), function (id)
        return Fk:getCardById(to_select):compareColorWith(Fk:getCardById(id))
      end)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and player:inMyAttackRange(to_select, nil, selected_cards)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:throwCard(effect.cards, zhenliang.name, player, player)
    if not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = zhenliang.name,
      }
    end
    if #target:getCardIds("e") > 0 then
      room:throwCard(room:tableRandomPick(target:getCardIds("e")), zhenliang.name, target, player)
    end
  end,
})

zhenliang:addEffect(fk.AfterCardsMove, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhenliang.name) and player.room:getCurrent() ~= player and
      player:getSwitchSkillState(zhenliang.name) == fk.SwitchYin and
      #player:getPile("luzhi_duty") > 0 then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player.room.discard_pile, info.cardId) and
              table.find(player:getPile("luzhi_duty"), function (id)
                return info.beforeCard.type == Fk:getCardById(id).type
              end) then
              return true
            end
          end
        elseif move.from == nil then
          if move.moveReason == fk.ReasonUse or move.moveReason == fk.ReasonResponse then
            local use_event = player.room.logic:getCurrentEvent().parent
            if use_event ~= nil and (use_event.event == GameEvent.UseCard or use_event.event == GameEvent.RespondCard) then
              local use = use_event.data
              if use.from == player then
                for _, info in ipairs(move.moveInfo) do
                  if table.contains(Card:getIdList(use.card), info.cardId) and
                    table.contains(player.room.discard_pile, info.cardId) and
                    table.find(player:getPile("luzhi_duty"), function (id)
                      return info.beforeCard.type == Fk:getCardById(id).type
                    end) then
                    return true
                  end
                end
              end
            end
          elseif move.moveReason == fk.ReasonPindian then
            local pindian_event = player.room.logic:getCurrentEvent():findParent(GameEvent.Pindian)
            if pindian_event then
              local card_ids = {}
              pindian_event:searchEvents(GameEvent.MoveCards, 1, function(e2)
                if e2.parent and e2.parent.id == pindian_event.id then
                  for _, move2 in ipairs(e2.data) do
                    if move2.from == player and move2.moveReason == fk.ReasonPindian and move2.toArea == Card.Processing then
                      for _, info in ipairs(move2.moveInfo) do
                        if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) then
                          table.insertIfNeed(card_ids, info.cardId)
                        end
                      end
                    end
                  end
                end
              end)
              if #card_ids > 0 then
                for _, info in ipairs(move.moveInfo) do
                  if info.fromArea == Card.Processing and
                    table.contains(player.room.discard_pile, info.cardId) and
                    table.contains(card_ids, info.cardId) and
                    table.find(player:getPile("luzhi_duty"), function (id)
                      return info.beforeCard.type == Fk:getCardById(id).type
                    end) then
                    return true
                  end
                end
              end
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = zhenliang.name,
      prompt = "#ty_m__zhenliang-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    event:getCostData(self).tos[1]:drawCards(2, zhenliang.name)
  end,
})

return zhenliang
