
local mieji = fk.CreateSkill {
  name = "wzzz__mieji",
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__mieji_1v2"
    else
      return "wzzz__mieji_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__mieji"] = "灭计",
  [":wzzz__mieji"] = "出牌阶段限一次，你可以展示一张武器牌或锦囊牌并置于牌堆顶，然后令一名有手牌的其他角色选择一项："..
  "1.交给你一张锦囊牌；2.依次弃置两张非锦囊牌，若无法弃置第二张牌，则展示所有手牌。<br>"..
  "若为团队模式，修改为：出牌阶段限一次，你可以展示一张黑色锦囊牌并置于牌堆顶，然后令一名有手牌的其他角色选择一项："..
  "1.弃置一张锦囊牌；2.依次弃置两张非锦囊牌，若无法弃置第二张牌，则展示所有手牌。",

  [":wzzz__mieji_1v2"] = "出牌阶段限一次，你可以展示一张黑色锦囊牌并置于牌堆顶，然后令一名有手牌的其他角色选择一项："..
  "1.弃置一张锦囊牌；2.依次弃置两张非锦囊牌，若无法弃置第二张牌，则展示所有手牌。",
  [":wzzz__mieji_role"] = "出牌阶段限一次，你可以展示一张武器牌或锦囊牌并置于牌堆顶，然后令一名有手牌的其他角色选择一项："..
  "1.交给你一张锦囊牌；2.依次弃置两张非锦囊牌，若无法弃置第二张牌，则展示所有手牌。",

  ["#wzzz__mieji_1v2"] = "灭计：将一张黑色锦囊牌置于牌堆顶，令一名角色选择弃一张锦囊牌或弃两张非锦囊牌",
  ["#wzzz__mieji_role"] = "灭计：将一张武器牌或锦囊牌置于牌堆顶，令一名角色选择交给你一张锦囊牌或弃两张非锦囊牌",
  ["#wzzz__mieji-give"] = "灭计：交给 %src 一张锦囊牌，或依次弃置两张非锦囊牌",
  ["#wzzz__mieji-discard1"] = "灭计：弃置一张锦囊牌，或依次弃置两张非锦囊牌",
  ["#wzzz__mieji-discard2"] = "灭计：再弃置一张非锦囊牌",

  ["$wzzz__mieji1"] = "我要的是斩草除根。",
  ["$wzzz__mieji2"] = "叫天天不应，叫地地不灵~",
}

mieji:addEffect("active", {
  anim_type = "offensive",
  prompt = function (self, player, selected_cards, selected_targets)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "#wzzz__mieji_1v2"
    else
      return "#wzzz__mieji_role"
    end
  end,
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(mieji.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      local card = Fk:getCardById(to_select)
      if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
        return card.type == Card.TypeTrick and card.color == Card.Black
      else
        return card.sub_type == Card.SubtypeWeapon or card.type == Card.TypeTrick
      end
    end
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and not to_select:isKongcheng() and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    player:showCards(effect.cards)
    if not table.contains(player:getCardIds("he"), effect.cards[1]) then return end
    room:moveCards({
      ids = effect.cards,
      from = player,
      toArea = Card.DrawPile,
      moveReason = fk.ReasonJustMove,
      skillName = mieji.name,
    })
    if target.dead then return end
    if room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode") or room:isGameMode("3v3_mode") then
      local card = room:askToDiscard(target, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = mieji.name,
        cancelable = false,
        prompt = "wzzz__mieji-discard1"
      })
      if Fk:getCardById(card[1]).type ~= Card.TypeTrick and not target.dead then
        card = room:askToDiscard(target, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = mieji.name,
          cancelable = false,
          pattern = ".|.|.|.|.|^trick",
          prompt = "#wzzz__mieji-discard2",
        })
        if #card == 0 then
          target:showCards(target:getCardIds("h"))
        end
      end
    else
      local tricks, non_tricks = {}, target:getCardIds("e")
      for _, id in ipairs(target:getCardIds("h")) do
        if Fk:getCardById(id).type == Card.TypeTrick then
          table.insert(tricks, id)
        elseif not target:prohibitDiscard(id) then
          table.insert(non_tricks, id)
        end
      end
      if #tricks + #non_tricks == 0 then
        target:showCards(target:getCardIds("h"))
        return
      end
      local card = room:askToCards(target, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = mieji.name,
        cancelable = false,
        pattern = tostring(Exppattern{ id = table.connect(tricks, non_tricks) }),
        prompt = "#wzzz__mieji-give:"..player.id,
      })
      if Fk:getCardById(card[1]).type == Card.TypeTrick then
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, mieji.name, nil, true, target)
      else
        room:throwCard(card, mieji.name, target, target)
        if not target.dead then
          card = room:askToDiscard(target, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = mieji.name,
            cancelable = false,
            pattern = ".|.|.|.|.|^trick",
            prompt = "#wzzz__mieji-discard2",
          })
          if #card == 0 then
            target:showCards(target:getCardIds("h"))
          end
        end
      end
    end
  end,
})

return mieji
