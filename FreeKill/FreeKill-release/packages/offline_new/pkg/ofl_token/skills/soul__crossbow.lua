
local sk = fk.CreateSkill {
  name = "#soul__crossbow_skill",
  attached_equip = "soul__crossbow",
}

sk:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    if player:hasSkill(sk.name) and card and card.trueName == "slash" and scope == Player.HistoryPhase then
      local cardIds = table.connect(Card:getIdList(card), card.fake_subcards)
      local crossbows = table.filter(player:getEquipCards(Card.SubtypeWeapon), function(c)
        return table.contains(c:getEquipSkills(player), Fk.skills[sk.name])
      end)
      return #crossbows == 0 or not table.every(crossbows, function(c)
        return table.contains(cardIds, c.id)
      end)
    end
  end,
})

sk:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(sk.name) and player.phase == Player.Play and
      data.card.trueName == "slash" and not data.extraUse and player:usedCardTimes("slash", Player.HistoryPhase) > 1
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:broadcastPlaySound("./packages/standard_cards/audio/card/crossbow")
    room:setEmotion(player, "./packages/standard_cards/image/anim/crossbow")
    room:sendLog{
      type = "#InvokeSkill",
      from = player.id,
      arg = "crossbow",
    }
  end,
})

sk:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(sk.name) and
      not data.to:isKongcheng() and
      table.find(player.room.players, function (p)
        return p.dead
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.map(table.filter(room.players, function(p)
      return p.dead
    end), function(p)
      return "seat#" .. tostring(p.seat)
    end)
    local choices = room:askToChoices(player, {
      choices = targets,
      min_num = 0,
      max_num = #targets,
      skill_name = sk.name,
      prompt = "#soul__crossbow-choose::"..data.to.id,
      cancelable = true,
    })
    if #choices > 0 then
      local tos = {}
      for _, choice in ipairs(choices) do
        for _, p in ipairs(room.players) do
          if p.seat == tonumber(string.sub(choice, 6)) then
            table.insert(tos, p)
          end
        end
      end
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if data.to:isKongcheng() then return end
      local card = room:askToChooseCards(p, {
        target = data.to,
        min = 1,
        max = 1,
        flag = { card_data = { { "$Hand", data.to:getCardIds("h") } } },
        skill_name = sk.name,
        prompt = "#soul__crossbow-recast::"..data.to.id,
        --cancelable = true,
      })
      if #card > 0 then
        room:recastCard(card, data.to, sk.name)
      end
    end
  end,
})

return sk
