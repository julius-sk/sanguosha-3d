
local jijun = fk.CreateSkill {
  name = "ty_m__jijun",
  derived_piles = "zhangliang_fang",
}

Fk:loadTranslationTable{
  ["ty_m__jijun"] = "集军",
  [":ty_m__jijun"] = "当你使用一张牌后，若没有指定其他角色为目标，你可以进行一次判定，然后你可以将此判定牌置于你的武将牌上，称为“方”。",

  ["$ty_m__jijun1"] = "",
  ["$ty_m__jijun2"] = "",
}

jijun:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jijun.name) and
      not table.find(data.tos, function (p)
        return p ~= player
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = jijun.name,
    }
    room:judge(judge)
  end,
})

jijun:addEffect(fk.AfterCardsMove, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player.dead then return false end
    local ids = {}
    local room = player.room
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason == fk.ReasonJudge then
        local judge_event = room.logic:getCurrentEvent():findParent(GameEvent.Judge)
        if judge_event and judge_event.data.who == player and judge_event.data.reason == jijun.name then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.Processing and table.contains(room.discard_pile, info.cardId) then
              table.insertIfNeed(ids, info.cardId)
            end
          end
        end
      end
    end
    ids = room.logic:moveCardsHoldingAreaCheck(ids)
    if #ids > 0 then
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jijun.name,
      prompt = "#jijun-invoke:::"..Fk:getCardById(event:getCostData(self).cards[1]):toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile("zhangliang_fang", event:getCostData(self).cards, true, jijun.name)
  end,
})

return jijun
