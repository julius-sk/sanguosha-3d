local pizu = fk.CreateSkill{
  name = "mini__pizu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__pizu"] = "圮族",
  [":mini__pizu"] = "锁定技，当你于回合内对一名角色造成伤害后（每名角色限一次），你亮出牌堆顶X张牌并可以使用其中任意张牌，"..
  "然后你弃置未使用数量的手牌（X为场上已受到你造成伤害的角色数且至多为4）。然后若你已受伤且对场上所有其他角色均造成过伤害，"..
  "你增加1点体力上限，回复1点体力，修改〖方命〗并失去此技能。",

  ["#mini__pizu-use"] = "圮族：你可以使用其中任意张牌",

  ["$mini__pizu1"] = "",
  ["$mini__pizu2"] = "",
}

pizu:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(pizu.name) and player.room:getCurrent() == player and
      not table.contains(player:getTableMark(pizu.name), data.to)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, pizu.name, data.to)
    local tos = {}
    room.logic:getActualDamageEvents(1, function (e)
      if e.data.from == player and not e.data.to.dead then
        table.insertIfNeed(tos, e.data.to)
      end
    end, Player.HistoryGame)
    local n = math.min(#tos, 4)
    if n > 0 then
      local cards = room:getNCards(n)
      room:turnOverCardsFromDrawPile(player, cards, pizu.name)
      while #cards > 0 and not player.dead do
        local use = room:askToUseRealCard(player, {
          pattern = cards,
          skill_name = pizu.name,
          prompt = "#mini__pizu-use",
          expand_pile = cards,
          cancelable = true,
        })
        if use then
          cards = table.filter(cards, function (id)
            return room:getCardArea(id) == Card.Processing
          end)
        else
          break
        end
      end
      if #cards > 0 then
        if not player.dead then
          room:askToDiscard(player, {
            min_num = #cards,
            max_num = #cards,
            include_equip = false,
            skill_name = pizu.name,
            cancelable = false,
          })
        end
        room:cleanProcessingArea(cards)
      end
    end
    if player.dead or not player:isWounded() then return end
    tos = room:getOtherPlayers(player, false)
    room.logic:getActualDamageEvents(1, function (e)
      if e.data.from == player then
        table.removeOne(tos, e.data.to)
      end
    end, Player.HistoryGame)
    if #tos == 0 then
      room:changeMaxHp(player, 1)
      if player.dead then return end
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = pizu.name,
      }
      if player.dead then return end
      room:setPlayerMark(player, "mini__fangming", 1)
      room:handleAddLoseSkills(player, "-mini__pizu")
    end
  end,
})

return pizu
