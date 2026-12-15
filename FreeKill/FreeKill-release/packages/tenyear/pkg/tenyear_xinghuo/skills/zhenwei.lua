local zhenwei = fk.CreateSkill {
  name = "ty_ex__zhenwei",
}

Fk:loadTranslationTable{
  ["ty_ex__zhenwei"] = "镇卫",
  [":ty_ex__zhenwei"] = "当其他角色成为【杀】或黑色锦囊牌的唯一目标时，若该角色的体力值不大于你，你可以弃置一张牌并选择一项：1.摸一张牌，"..
  "然后将此牌转移给你；2.令此牌无效，然后当前回合结束后，使用者获得此牌。",

  ["#ty_ex__zhenwei-invoke"] = "镇卫：%src 对 %dest 使用%arg，你可以弃置一张牌执行一项",
  ["#ty_ex__zhenwei-choice"] = "镇卫：%src 对 %dest 使用%arg，请选择一项",
  ["ty_ex__zhenwei_transfer"] = "摸一张牌，目标转移给你",
  ["ty_ex__zhenwei_recycle"] = "令此牌无效",

  ["$ty_ex__zhenwei1"] = "想攻城，问过我没有？",
  ["$ty_ex__zhenwei2"] = "有我坐镇，我军焉能有失？",
}

zhenwei:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhenwei.name) and not player:isNude() and data.from ~= player and target ~= player and
      (data.card.trueName == "slash" or (data.card.type == Card.TypeTrick and data.card.color == Card.Black)) and
      data:isOnlyTarget(target) and not data.cancelled and target.hp <= player.hp
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = zhenwei.name,
      cancelable = true,
      prompt = "#ty_ex__zhenwei-invoke:"..data.from.id..":"..data.to.id..":"..data.card:toLogString(),
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local skillName = zhenwei.name
    local room = player.room
    room:throwCard(event:getCostData(self).cards, skillName, player, player)
    if player.dead then return end
    local choice = room:askToChoice(player, {
      choices = { "ty_ex__zhenwei_transfer", "ty_ex__zhenwei_recycle" },
      skill_name = skillName,
      prompt = "#ty_ex__zhenwei-choice:"..data.from.id..":"..data.to.id..":"..data.card:toLogString(),
    })
    if choice == "ty_ex__zhenwei_transfer" then
      player:drawCards(1, skillName)
      if not player.dead and not data.from:isProhibited(player, data.card) and
        data.card.skill:modTargetFilter(data.from, player, {}, data.card, { bypass_distances = true }) then
        if data:cancelCurrentTarget() then
          data:addTarget(player)
        end
      end
    else
      data:cancelAllTarget()
      if not data.from.dead and room:getCardArea(data.card) == Card.Processing then
        data.from:addToPile(skillName, data.card, true, skillName)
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
