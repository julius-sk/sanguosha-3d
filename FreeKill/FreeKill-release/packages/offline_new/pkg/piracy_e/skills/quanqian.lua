local quanqian = fk.CreateSkill {
  name = "ofl__quanqian",
  tags = { Skill.Spirited },
}

Fk:loadTranslationTable{
  ["ofl__quanqian"] = "劝迁",
  [":ofl__quanqian"] = "<a href='#SpiritedSkillDesc'>昂扬技</a>，出牌阶段限一次，你可以将任意张花色不同的牌交给一名其他角色，" ..
  "若给出的牌花色数不小于2，你从牌堆中随机获得一张装备牌。然后你选择一项：1.将手牌摸至与其手牌数相同；" ..
  "2.观看其手牌并选择一种花色，然后获得其手牌中所有此花色的牌。<a href='#SpiritedSkillDesc'>激昂</a>：你弃置六张手牌。",

  ["#ofl__quanqian"] = "劝迁：将花色不同的手牌交给一名角色，然后选择摸牌或获得其手牌",
  ["@ofl__quanqian"] = "劝迁",
  ["ofl__quanqian_draw"] = "手牌摸至%arg张",
  ["ofl__quanqian_get"] = "观看%dest手牌并获得其中一种花色的牌",
  ["#ofl__quanqian-choose"] = "劝迁：选择一种花色，获得%dest手牌中所有此花色的牌",
}

local U = require "packages.utility.utility"

quanqian:addEffect("active", {
  anim_type = "support",
  prompt = "#ofl__quanqian",
  can_use = function(self, player)
    return player:usedSkillTimes(quanqian.name, Player.HistoryPhase) == 0 and player:getMark("@ofl__quanqian") == 0
  end,
  target_num = 1,
  min_card_num = 1,
  max_card_num = 4,
  card_filter = function(self, player, to_select, selected)
    return table.every(selected, function (id)
      return Fk:getCardById(to_select):compareSuitWith(Fk:getCardById(id), true)
    end)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local target = effect.tos[1]
    local player = effect.from
    room:setPlayerMark(player, "@ofl__quanqian", 6)
    local cards = effect.cards
    room:moveCardTo(cards, Player.Hand, target, fk.ReasonGive, quanqian.name, nil, false, player)
    if player.dead then return end
    if #cards > 1 then
      local card = room:getCardsFromPileByRule(".|.|.|.|.|equip")
      if #card > 0 then
        room:obtainCard(player, card, false, fk.ReasonJustMove, player, quanqian.name)
        if player.dead then return end
      end
    end
    local choices = { "ofl__quanqian_draw:::" .. target:getHandcardNum(), "ofl__quanqian_get::" .. target.id }
    if target:isKongcheng() then
      table.remove(choices, 2)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = quanqian.name,
    })
    if choice:startsWith("ofl__quanqian_draw") then
      local num = target:getHandcardNum() - player:getHandcardNum()
      if num > 0 then
        player:drawCards(num, quanqian.name)
      end
    else
      cards = target:getCardIds("h")
      local listNames = { "log_spade", "log_club", "log_heart", "log_diamond" }
      local listCards = { {}, {}, {}, {} }
      for _, id in ipairs(cards) do
        local suit = Fk:getCardById(id).suit
        if suit ~= Card.NoSuit then
          table.insert(listCards[suit], id)
        end
      end
      if next(listCards) then
        choice = U.askForChooseCardList(room, player, listNames, listCards, 1, 1, quanqian.name,
          "#ofl__quanqian-choose::" .. target.id, false, false)
        cards = table.filter(cards, function(cid)
          return Fk:getCardById(cid):getSuitString(true) == choice[1]
        end)
        room:obtainCard(player, cards, false, fk.ReasonPrey, player, quanqian.name)
      end
    end
  end,
})

quanqian:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if player:getMark("@ofl__quanqian") > 0 then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and move.from == player and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.from == player and move.moveReason == fk.ReasonDiscard then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            player.room:removePlayerMark(player, "@ofl__quanqian", 1)
          end
        end
      end
    end
  end,
})

quanqian:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@ofl__quanqian", 0)
end)

return quanqian
