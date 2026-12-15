
local lianying = fk.CreateSkill{
  name = "ty_m__lianying",
}

Fk:loadTranslationTable{
  ["ty_m__lianying"] = "连营",
  [":ty_m__lianying"] = "当你失去最后一张手牌后，你可以令至多X名角色各摸一张牌（X为你此次失去的手牌数）。"..
  "若你因此摸到锦囊牌或装备牌，则再摸一张牌。",

  ["#ty_m__lianying-invoke"] = "连营：你可以令至多%arg名角色摸一张牌",

  ["$ty_m__lianying1"] = "",
  ["$ty_m__lianying2"] = "",
}

lianying:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(lianying.name) and player:isKongcheng() then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            n = n + 1
            if n >= #room.alive_players then
              break
            end
          end
        end
      end
    end
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = n,
      prompt = "#ty_m__lianying-invoke:::"..n,
      skill_name = lianying.name
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead then
        local cards = p:drawCards(1, lianying.name)
        if p == player and #cards > 0 and not player.dead and Fk:getCardById(cards[1]).type ~= Card.TypeBasic then
          player:drawCards(1, lianying.name)
        end
      end
    end
  end,
})

return lianying
