
local xianfeng = fk.CreateSkill {
  name = "xianfeng",
}

Fk:loadTranslationTable{
  ["xianfeng"] = "衔锋",
  [":xianfeng"] = "当你受到1点伤害后，你可以弃置伤害来源一张牌，若此牌花色的牌本回合首次进入弃牌堆，你获得之。",

  ["#xianfeng-invoke"] = "衔锋：你可以弃置 %dest 一张牌，若为本回合首次进入弃牌堆的花色则获得之",
}

xianfeng:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(xianfeng.name) and
      data.from and
      data.from:isAlive() and
      not data.from:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = xianfeng.name,
      prompt = "#xianfeng-invoke::"..data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card
    if data.from == player then
      card = room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = xianfeng.name,
        cancelable = false,
        skip = true,
      })[1]
    else
      card = room:askToChooseCard(player, {
        target = data.from,
        flag = "he",
        skill_name = xianfeng.name,
      })
    end

    if not card then
      return false
    end

    local yes = true
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard:compareSuitWith(Fk:getCardById(card)) then
              yes = false
              return true
            end
          end
        end
      end
    end, Player.HistoryTurn)
    room:throwCard(card, xianfeng.name, data.from, player)
    if yes and not player.dead and table.contains(room.discard_pile, card) then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, xianfeng.name, nil, true, player)
    end
  end,
})

return xianfeng
