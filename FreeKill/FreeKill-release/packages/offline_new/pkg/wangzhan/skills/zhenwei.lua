
local zhenwei = fk.CreateSkill {
  name = "wzzz__zhenwei",
}

Fk:loadTranslationTable{
  ["wzzz__zhenwei"] = "镇卫",
  [":wzzz__zhenwei"] = "当其他角色成为【杀】或黑色锦囊牌的唯一目标时，若其体力值小于你，你可以弃置一张牌并选择一项："..
  "1.摸一张牌，然后将此牌转移给你；2.若此牌为非虚拟牌，你令此牌无效，回合结束后，使用者获得此牌。",

  ["#wzzz__zhenwei-invoke"] = "镇卫：%src 对 %dest 使用%arg，你可以弃置一张牌执行一项",

  ["$wzzz__zhenwei1"] = "想攻城，问过我没有？",
  ["$wzzz__zhenwei2"] = "有我坐镇，我军焉能有失？",
}

zhenwei:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhenwei.name) and not player:isNude() and
      data.from ~= player and target.hp < player.hp and
      (data.card.trueName == "slash" or (data.card.type == Card.TypeTrick and data.card.color == Card.Black)) and
      data:isOnlyTarget(target) and not data.cancelled
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "zhenwei_active",
      prompt = "#wzzz__zhenwei-invoke:"..data.from.id..":"..data.to.id..":"..data.card:toLogString(),
      cancelable = true,
      extra_data = {
        from = data.from.id,
        card = data.card:toLogString(),
      }
    })
    if success and dat then
      event:setCostData(self, { tos = { target }, choice = dat.interaction, cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:throwCard(event:getCostData(self).cards, zhenwei.name, player, player)
    if choice:startsWith("zhenwei_transfer") then
      if not player.dead then
        player:drawCards(1, zhenwei.name)
      end
      if not data.from:isProhibited(player, data.card) and not player.dead then
        if data:cancelCurrentTarget() then
          data:addTarget(player)
        end
      end
    else
      data.use:setNullified()
      if not data.from.dead and room:getCardArea(data.card) == Card.Processing then
        data.from:addToPile(zhenwei.name, data.card, true, zhenwei.name)
      end
    end
  end,
})

zhenwei:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return #player:getPile(zhenwei.name) > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(player:getPile(zhenwei.name), Card.PlayerHand, player, fk.ReasonJustMove)
  end,
})

return zhenwei
