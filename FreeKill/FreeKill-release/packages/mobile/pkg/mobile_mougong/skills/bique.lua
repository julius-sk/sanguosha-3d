
local bique = fk.CreateSkill{
  name = "bique",
}

Fk:loadTranslationTable{
  ["bique"] = "裨阙",
  [":bique"] = "出牌阶段限一次，你可以观看一名其他角色的手牌，然后你可以交给其任意张其未拥有牌名的手牌，并可以将手牌数调整至你此次交出的牌名数。",

  ["#bique"] = "裨阙：观看一名角色的手牌，你可以交给其任意张手牌",
  ["#bique-give"] = "裨阙：你可以交给 %dest 任意张牌，然后可以调整手牌数至交出的牌名数",
  ["#bique-draw"] = "裨阙：是否将手牌数调整至%arg？",

  ["$bique1"] = "但持宫中不损，不使阙漏有加。",
  ["$bique2"] = "国以冒蹙而损，不因均平而亡。",
}

bique:addEffect("active", {
  anim_type = "support",
  prompt = "#bique",
  can_use = function(self, player)
    return player:usedSkillTimes(bique.name, Player.HistoryPhase) < 1
  end,
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:viewCards(player, {
      cards = target:getCardIds("h"),
      skill_name = bique.name,
      prompt = "$ViewCardsFrom:"..target.id,
    })
    if player:isKongcheng() then return end
    local cards = player:getCardIds("h")
    for i = #cards, 1, -1 do
      for _, id in ipairs(target:getCardIds("h")) do
        if Fk:getCardById(cards[i]).trueName == Fk:getCardById(id).trueName then
          table.remove(cards, i)
          break
        end
      end
    end
    cards = room:askToCards(player, {
      skill_name = bique.name,
      min_num = 1,
      max_num = 999,
      include_equip = false,
      pattern = tostring(Exppattern{ id = cards }),
      prompt = "#bique-give::" .. target.id,
      cancelable = true,
    })
    if #cards > 0 then
      local names = {}
      for _, id in ipairs(cards) do
        table.insertIfNeed(names, Fk:getCardById(id).trueName)
      end
      room:moveCardTo(cards, Card.PlayerHand, target, fk.ReasonGive, bique.name, nil, false, player)
      if not player.dead and
        room:askToSkillInvoke(player, {
          skill_name = bique.name,
          prompt = "#bique-draw:::"..#names,
        }) then
        local n = player:getHandcardNum() - #names
        if n > 0 then
          room:askToDiscard(player, {
            min_num = n,
            max_num = n,
            include_equip = false,
            skill_name = bique.name,
            cancelable = false,
          })
        elseif n < 0 then
          player:drawCards(-n, bique.name)
        end
      end
    end
  end,
})

return bique
