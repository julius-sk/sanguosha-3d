
local dingbu = fk.CreateSkill({
  name = "dingbu",
})

Fk:loadTranslationTable{
  ["dingbu"] = "定卜",
  [":dingbu"] = "当一名角色的判定牌生效前，你可以展示一张手牌代替之。若如此做，此次判定结算结束后，你可以使用你展示的牌或摸一张牌。",

  ["#dingbu-ask"] = "定卜：你可以展示一张手牌，代替 %dest 的“%arg”判定",
  ["#dingbu-use"] = "定卜：你可以使用你展示的牌，或点“取消”摸一张牌",
}

dingbu:addEffect(fk.AskForRetrial, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(dingbu.name) and not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = dingbu.name,
      prompt = "#dingbu-ask::"..data.who.id..":"..data.reason,
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    local card = Fk:getCardById(id)
    local new_card = Fk:cloneCard(card.name, card.suit, card.number)
    new_card.id = data.card.id
    new_card.skillName = dingbu.name
    data.card = new_card
    room:sendLog{
      type = "#ChangedJudge",
      from = player.id,
      to = { data.who.id },
      arg2 = new_card:toLogString(),
      arg = dingbu.name,
    }
    data.extra_data = data.extra_data or {}
    data.extra_data.dingbu = data.extra_data.dingbu or {}
    data.extra_data.dingbu[player] = id
    player:showCards(id)
  end,
})

dingbu:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return not player.dead and
      data.extra_data and (data.extra_data.dingbu or {})[player]
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local id = data.extra_data.dingbu[player]
    if table.contains(player:getCardIds("h"), id) then
      if not room:askToUseRealCard(player, {
        pattern = { id },
        skill_name = dingbu.name,
        prompt = "#dingbu-use",
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      }) then
        player:drawCards(1, dingbu.name)
      end
    else
      player:drawCards(1, dingbu.name)
    end
  end,
})

return dingbu
