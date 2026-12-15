
local xiezheng = fk.CreateSkill{
  name = "ofl__xiezheng",
}

Fk:loadTranslationTable{
  ["ofl__xiezheng"] = "挟征",
  [":ofl__xiezheng"] = "出牌阶段限一次，你可以弃置一号位一张牌，视为你使用一张【决斗】，若你因此受到伤害，获得伤害来源一张牌。",

  ["#ofl__xiezheng"] = "挟征：弃置一号位一张牌，你视为使用一张【决斗】",
  ["#ofl__xiezheng-use"] = "挟征：请视为使用一张【决斗】",
  ["#ofl__xiezheng-prey"] = "挟征：获得 %dest 一张牌",


  ["$ofl__xiezheng1"] = "臣请陛下亲讨乱贼，以昭帝威！",
  ["$ofl__xiezheng2"] = "天子亲征，淮南之乱，不日可平！",
}

xiezheng:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl__xiezheng",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(xiezheng.name, Player.HistoryPhase) == 0 and
      table.find(Fk:currentRoom():getPlayerBySeat(1):getCardIds("he"), function (id)
        return not player:prohibitDiscard(id)
      end)
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local lord = room:getPlayerBySeat(1)
    if lord == player then
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = xiezheng.name,
        prompt = "#ofl__xiezheng",
        cancelable = false,
      })
    else
      room:doIndicate(player, { lord })
      local card = room:askToChooseCard(player, {
        target = lord,
        flag = "he",
        skill_name = xiezheng.name,
        prompt = "#ofl__xiezheng",
      })
      room:throwCard(card, xiezheng.name, lord, player)
    end
    if player.dead then return end
    room:askToUseVirtualCard(player, {
      name = "duel",
      skill_name = xiezheng.name,
      prompt = "#ofl__xiezheng-use",
      cancelable = false,
    })
  end,
})

xiezheng:addEffect(fk.Damaged, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead and
      data.card and table.contains(data.card.skillNames, xiezheng.name) then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event and use_event.data.from == player then
        if data.from == player then
          return #player:getCardIds("e") > 0
        else
          return data.from and not data.from:isNude()
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = data.from,
      flag = data.from == player and "e" or "he",
      skill_name = xiezheng.name,
      prompt = "#ofl__xiezheng-prey::"..data.from.id,
    })
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, xiezheng.name, nil, false, player)
  end
})

return xiezheng

