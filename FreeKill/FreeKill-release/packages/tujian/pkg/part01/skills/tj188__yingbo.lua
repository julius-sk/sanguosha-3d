-- General: tj188__moulvmeng (谋吕蒙)  Skill: tj188__yingbo (英博)
-- adapted from tenyear/pkg/tenyear_mou/skills/yingbo.lua (GPL-3.0)
local tj188__yingbo = fk.CreateSkill {
  name = "tj188__yingbo",
}

Fk:loadTranslationTable{
  ["tj188__yingbo"] = "英博",
  [":tj188__yingbo"] = "若本轮有角色使用过你使用的伤害牌，则此牌造成的伤害改为火焰伤害且伤害+1；否则此牌不能被响应且结算结束后你可以将之交给一名其他角色。",

  ["#tj188__yingbo-choose"] = "英博：你可以将%arg交给一名其他角色",

}

tj188__yingbo:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj188__yingbo.name) and
      data.card.is_damage_card
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    if #room.logic:getEventsByRule(GameEvent.UseCard, 1, function (e)
      return e.data.card.trueName == data.card.trueName and e.data ~= data
    end, nil, Player.HistoryRound) > 0 then
      data.additionalDamage = (data.additionalDamage or 0) + 1
      data.extra_data.yingbo1 = true
    else
      data.disresponsiveList = table.simpleClone(room.players)
      data.extra_data.yingbo2 = player
    end
  end,
})

tj188__yingbo:addEffect(fk.PreDamage, {
  can_refresh = function(self, event, target, player, data)
    if data.card and data.damageType ~= fk.FireDamage then
      local room = player.room
      local card_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if not card_event then return false end
      return (card_event.data.extra_data or {}).yingbo1
    end
  end,
  on_refresh = function(self, event, target, player, data)
    data.damageType = fk.FireDamage
  end,
})

tj188__yingbo:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and
      data.extra_data and data.extra_data.yingbo2 == player and
      player.room:getCardArea(data.card) == Card.Processing and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      skill_name = tj188__yingbo.name,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#tj188__yingbo-choose:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:moveCardTo(data.card, Card.PlayerHand, to, fk.ReasonGive, tj188__yingbo.name, nil, true, player)
  end,
})

-- AI: pass the used damage card on to the friend with the fewest hand cards (never to an enemy)
tj188__yingbo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

return tj188__yingbo
