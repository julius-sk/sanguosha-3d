-- General: tj002__weicaocao (威曹操)  Skill: 军合
-- adapted from tenyear/pkg/tenyear_wei/skills/junhe.lua (FreeKill community package, GPL-3.0)

local tj002__junhe = fk.CreateSkill{
  name = "tj002__junhe",
}

Fk:loadTranslationTable{
  ["tj002__junhe"] = "军合",
  [":tj002__junhe"] = "游戏开始或准备阶段，你可以展示任意张颜色/类别相同的牌并获得“军合”效果：你下X次（X为你展示的牌数+1）：造成伤害时，可弃置一张与展示牌颜色/类别相同的牌令此伤害+1；受到伤害后，摸两张牌。",

  ["#tj002__junhe-invoke"] = "军合：你可展示任意张颜色或类别相同的牌，获得展示牌数+1次“军合”效果",
  ["@tj002__junhe"] = "军合",
  ["#tj002__junhe-discard"] = "军合：你可弃置一张%arg牌，令此伤害+1",
  ["#tj002__junhe-discard_combine"] = "军合：你可弃置一张%arg牌或%arg2，令此伤害+1",

}

tj002__junhe:addAuxActiveSkill("tj002__junhe_active", {
  min_card_num = 1,
  target_num = 0,
  card_filter = function (self, player, to_select, selected)
    if #selected > 0 then
      local colors, types = {}, {}
      for _, id in ipairs(selected) do
        table.insertIfNeed(colors, Fk:getCardById(id).color)
        table.insertIfNeed(types, Fk:getCardById(id).type)
      end
      if #colors > 1 then
        return Fk:getCardById(to_select).type == types[1]
      end
      if #types > 1 then
        return Fk:getCardById(to_select).color == colors[1]
      end
      return table.contains(colors, Fk:getCardById(to_select).color) or
        table.contains(types, Fk:getCardById(to_select).type)
    else
      return Fk:getCardById(to_select).color ~= Card.NoColor
    end
  end,
})

local junhe_spec = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(tj002__junhe.name) and
      player.phase == Player.Start and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(
      player,
      {
        skill_name = "tj002__junhe_active",
        prompt = "#tj002__junhe-invoke",
        cancelable = true,
      }
    )
    if success and dat then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}

    local firstCard = Fk:getCardById(cards[1])
    local color = firstCard:getColorString()
    local cardType = firstCard:getTypeString()
    player:showCards(cards)

    for _, id in ipairs(cards) do
      local card = Fk:getCardById(id)
      if card:getColorString() ~= color then
        color = nil
      end

      if card:getTypeString() ~= cardType then
        cardType = nil
      end

      if not (color or cardType) then
        return false
      end
    end
    room:setPlayerMark(player, "@tj002__junhe", #cards + 1)
    room:setPlayerMark(player, "tj002__junhe_record", { color = color, type = cardType })
  end,
}

tj002__junhe:addEffect(fk.EventPhaseStart, junhe_spec)

-- 游戏开始时也可以发动（牌面比官方多出的时机）
tj002__junhe:addEffect(fk.GameStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj002__junhe.name) and not player:isNude()
  end,
  on_cost = junhe_spec.on_cost,
  on_use = junhe_spec.on_use,
})

local removeJunheMark = function(player)
  local room = player.room
  room:removePlayerMark(player, "@tj002__junhe", 1)
  if player:getMark("@tj002__junhe") == 0 then
    room:setPlayerMark(player, "tj002__junhe_record", 0)
  end
end

tj002__junhe:addEffect(fk.DamageCaused, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and not player:isNude() and player:getMark("@tj002__junhe") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local junheRecord = player:getMark("tj002__junhe_record")
    local pattern
    local prompt
    if junheRecord.color and junheRecord.type then
      local canDiscard = table.filter(player:getCardIds("he"), function(id)
        local card = Fk:getCardById(id)
        return
          (
            card:getColorString() == junheRecord.color or
            card:getTypeString() == junheRecord.type
          ) and
          not player:prohibitDiscard(card)
      end)

      pattern = tostring(Exppattern{ id = canDiscard })
      prompt = "#tj002__junhe-discard_combine:::" .. junheRecord.color .. ":" .. junheRecord.type
    elseif junheRecord.color then
      pattern = ".|.|" .. junheRecord.color
      prompt = "#tj002__junhe-discard:::" .. junheRecord.color
    elseif junheRecord.type then
      pattern = ".|.|.|.|.|" .. junheRecord.type
      prompt = "#tj002__junhe-discard:::" .. junheRecord.type
    else
      return false
    end

    local ids = player.room:askToDiscard(
      player,
      {
        min_num = 1,
        max_num = 1,
        pattern = pattern,
        include_equip = true,
        skill_name = tj002__junhe.name,
        prompt = prompt,
        skip = true,
      }
    )

    if #ids > 0 then
      removeJunheMark(player)
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    player.room:throwCard(event:getCostData(self).cards, tj002__junhe.name, player, player)
    data:changeDamage(1)
  end,
})

tj002__junhe:addEffect(fk.Damaged, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@tj002__junhe") > 0
  end,
  on_use = function (self, event, target, player, data)
    removeJunheMark(player)
    player:drawCards(2, tj002__junhe.name)
  end,
})

-- 展示（不花牌）：展示同色牌最多的那一组，次数最多
tj002__junhe:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "tj002__junhe_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    local groups = { [Card.Red] = {}, [Card.Black] = {} }
    for _, id in ipairs(ai:getEnabledCards()) do
      local g = groups[Fk:getCardById(id).color]
      if g then table.insert(g, id) end
    end
    local pick = #groups[Card.Red] > #groups[Card.Black] and groups[Card.Red] or groups[Card.Black]
    if #pick == 0 then return nil end
    return { pick, {} }, 1
  end,
})
-- 造成伤害时：目标是敌人才弃一张最便宜的同色/同类牌加伤；受伤后摸两张总是发动
tj002__junhe:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true)
    local to = e and e.data.to
    if not (to and ai:isEnemy(to)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    if Fk:getCardById(cards[1]).trueName == "peach" then return {}, 0 end
    return { cards[1] }, 1
  end,
})
tj002__junhe:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj002__junhe
