
local tianyin = fk.CreateSkill {
  name = "tianyin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tianyin"] = "天音",
  [":tianyin"] = "锁定技，结束阶段，你从牌堆中获得每种类别的牌各一张，然后弃置Y张牌（Y为你本回合使用过的类别数）。"..
  "当你失去牌后，若一次性失去的类别数至少为：2，你摸一张牌；3，你回复1点体力。",

  ["$tianyin1"] = "抚琴体清心远，方成自然之趣。",
  ["$tianyin2"] = "心怀雅正，天音自得。",
}

tianyin:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianyin.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, type in ipairs({ "basic", "trick", "equip" }) do
      table.insertTable(cards, room:getCardsFromPileByRule(".|.|.|.|.|"..type))
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, tianyin.name, nil, false, player)
      if player.dead then return end
    end
    local types = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      if e.data.from == player then
        table.insertIfNeed(types, e.data.card.type)
      end
    end, Player.HistoryTurn)
    if #types > 0 then
      room:askToDiscard(player, {
        min_num = #types,
        max_num = #types,
        include_equip = true,
        skill_name = tianyin.name,
        cancelable = false,
      })
    end
  end,
})

tianyin:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tianyin.name) then
      local cards = {}
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local use = use_event.data
        if use.card.type == Card.TypeEquip and use.from == player then
          cards = Card:getIdList(use.card)
        end
      end
      local types = {}
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              not table.contains(cards, info.cardId) then
              table.insertIfNeed(types, info.beforeCard.type)
            end
          end
        end
        if move.to ~= player or move.toArea ~= Card.PlayerEquip then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.Processing and table.contains(cards, info.cardId) then
              table.insertIfNeed(types, info.beforeCard.type)
            end
          end
        end
      end
      if #types > 1 then
        event:setCostData(self, { n = #types })
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).n
    if n >= 2 then
      player:drawCards(1, tianyin.name)
      if player.dead then return end
    end
    if n >= 3 then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tianyin.name,
      }
    end
  end,
})

return tianyin
