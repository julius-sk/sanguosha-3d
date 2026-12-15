local wd__liangce = fk.CreateSkill {
  name = "wd__liangce"
}

Fk:loadTranslationTable{
  ['wd__liangce'] = '粮策',
  ['#wd__liangce-prompt'] = '粮策：你可以将一张基本牌当【五谷丰登】使用',
  ['#wd__liangce_trigger'] = '粮策',
  ['#liangce-choose'] = '粮策：你可以令一名角色获得【五谷丰登】剩余的亮出牌',
  [':wd__liangce'] = '①出牌阶段限一次，你可以将一张基本牌当【五谷丰登】使用。<br>②当【五谷丰登】亮出的牌结算完毕置入弃牌堆时，你可以令一名角色获得这些牌。',
}

wd__liangce:addEffect('viewas', {
  prompt = "#wd__liangce-prompt",
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeBasic
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("amazing_grace")
    card:addSubcard(cards[1])
    card.skillName = wd__liangce.name
    return card
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(wd__liangce.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
})

wd__liangce:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(wd__liangce.name) then
      local e = player.room.logic:getCurrentEvent().parent
      if e and e.event == GameEvent.UseCard then
        local use = e.data[1]
        if use.card.name == "amazing_grace" then
          local ids = {}
          for _, move in ipairs(data) do
            if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonPutIntoDiscardPile then
              for _, info in ipairs(move.moveInfo) do
                if player.room:getCardArea(info.cardId) == Card.DiscardPile then
                  table.insertIfNeed(ids, info.cardId)
                end
              end
            end
          end
          if #ids > 0 then
            event:setCostData(self, ids)
            return true
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local to = player.room:askToChoosePlayers(player, {
      targets = table.map(player.room:getAlivePlayers(), Util.IdMapper),
      min_num = 1,
      max_num = 1,
      prompt = "#liangce-choose",
      skill_name = wd__liangce.name
    })
    if #to > 0 then
      event:setCostData(self, {to[1], unpack(event:getCostData(self))})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:getPlayerById(event:getCostData(self)[1])
    room:obtainCard(to, event:getCostData(self)[2], true, fk.ReasonJustMove, to.id, wd__liangce.name)
  end,
})

return wd__liangce
