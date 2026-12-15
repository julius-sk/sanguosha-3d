
local bingxian = fk.CreateSkill{
  name = "bingxian",
}

Fk:loadTranslationTable{
  ["bingxian"] = "兵仙",
  [":bingxian"] = "当你成为牌的目标时，你可以弃置一张相同类型的牌令之对你无效，若弃置牌与之花色相同，你获得此牌并可以使用之。",

  ["#bingxian-invoke"] = "兵仙：你可以弃置一张%arg，令此%arg2对你无效，若花色相同则获得之且可以使用",
  ["#bingxian-use"] = "兵仙：你可以使用此牌",
}

bingxian:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bingxian.name) and
      not player:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = bingxian.name,
      pattern = ".|.|.|.|.|"..data.card:getTypeString(),
      prompt = "#bingxian-invoke:::"..data.card:getTypeString()..":"..data.card:toLogString(),
      cancelable = true,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local card = Fk:getCardById(event:getCostData(self).cards[1])
    room:throwCard(card, bingxian.name, player, player)
    data:setNullified(player)
    if player.dead then return end
    if card:compareSuitWith(data.card) and room:getCardArea(data.card) == Card.Processing then
      room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, bingxian.name, nil, true, player)
      if player.dead then return end
      if #Card:getIdList(data.card) == 1 then
        local id = data.card:getEffectiveId()
        if table.contains(player:getCardIds("h"), id) then
          room:askToUseRealCard(player, {
            pattern = { id },
            prompt = "#bingxian-use",
            skill_name = bingxian.name,
            cancelable = true,
            extra_data = {
              bypass_times = true,
              extraUse = true,
            }
          })
        end
      end
    end
  end,
})

return bingxian
