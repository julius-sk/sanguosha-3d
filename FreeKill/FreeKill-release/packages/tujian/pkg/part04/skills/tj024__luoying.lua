-- General: 谋曹植 (tj024__moucaozhi)
-- Skill: 落英 (tj024__luoying)
-- adapted from yj/pkg/yj2011/skills/luoying.lua

local luoying = fk.CreateSkill{
  name = "tj024__luoying",
}

Fk:loadTranslationTable{
  ["tj024__luoying"] = "落英",
  [":tj024__luoying"] = "当其他角色的一张♣牌非因使用而置入弃牌堆时，你可以获得之。",

  ["#tj024__luoying-choose"] = "落英：选择要获得的牌",
  ["tj024__luoying_all"] = "全部获得",
}

luoying:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(luoying.name) then return end
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonUse then
        if move.from and move.from ~= player then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip or
              info.fromArea == Card.PlayerJudge) and Fk:getCardById(info.cardId).suit == Card.Club then
              table.insertIfNeed(ids, info.cardId)
            end
          end
        elseif move.from == nil and (move.moveReason == fk.ReasonJudge or move.moveReason == fk.ReasonResponse) then
          -- judge cards / responded cards go through the processing area; find whose they are
          local owner
          if move.moveReason == fk.ReasonJudge then
            local e = room.logic:getCurrentEvent():findParent(GameEvent.Judge, true)
            owner = e and e.data.who
          else
            local e = room.logic:getCurrentEvent():findParent(GameEvent.RespondCard, true)
            owner = e and e.data.from
          end
          if owner and owner ~= player then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.Processing and Fk:getCardById(info.cardId).suit == Card.Club then
                table.insertIfNeed(ids, info.cardId)
              end
            end
          end
        end
      end
    end
    ids = table.filter(ids, function(id)
      return table.contains(room.discard_pile, id)
    end)
    ids = room.logic:moveCardsHoldingAreaCheck(ids)
    if #ids > 0 then
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(event:getCostData(self).cards, function(id)
      return table.contains(room.discard_pile, id)
    end)
    if #ids > 1 then
      local cards = room:askToChooseCardsAndChoice(player, {
        cards = ids,
        min_num = 1,
        max_num = #ids,
        skill_name = luoying.name,
        prompt = "#tj024__luoying-choose",
        cancel_choices = { "tj024__luoying_all" },
      })
      if #cards > 0 then
        ids = cards
      end
    end
    if #ids > 0 then
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, luoying.name, nil, true, player)
    end
  end,
})

-- AI：白拿牌，总是发动
luoying:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return luoying
