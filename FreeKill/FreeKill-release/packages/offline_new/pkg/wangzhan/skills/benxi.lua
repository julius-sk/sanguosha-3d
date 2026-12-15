
local benxi = fk.CreateSkill{
  name = "wzzz__benxi",
}

Fk:loadTranslationTable{
  ["wzzz__benxi"] = "奔袭",
  [":wzzz__benxi"] = "出牌阶段开始时，你可以弃置至多四张牌，令你本阶段计算与其他角色的距离-X、"..
  "你使用的下一张基本牌或普通锦囊牌可以额外指定至多X名你计算与其距离为1的角色为目标，"..
  "然后此牌结算结束后，若此牌造成过伤害，你摸X张牌（X为你以此法弃置的牌数）。",

  ["#wzzz__benxi-discard"] = "奔袭：弃置至多四张牌，本阶段使用第一张牌可额外指定等量目标",
  ["#wzzz__benxi-choose"] = "奔袭：你可以为此%arg额外指定至多%arg2个目标",
  ["@wzzz__benxi-phase"] = "奔袭减距离",
  ["@@wzzz__benxi-phase"] = "奔袭加目标",

  ["$wzzz__benxi1"] = "奋励奔袭，震荡宇宙！",
  ["$wzzz__benxi2"] = "阵遽奔袭，掩其不备！",
}

benxi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(benxi.name) and player.phase == Player.Play and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 4,
      include_equip = true,
      skill_name = benxi.name,
      cancelable = true,
      pattern = ".",
      prompt = "#wzzz__benxi-discard",
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    room:throwCard(cards, benxi.name, player)
    if player.dead then return false end
    room:addPlayerMark(player, "@wzzz__benxi-phase", #cards)
    room:addPlayerMark(player, "@@wzzz__benxi-phase")
  end,
})

benxi:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      player:getMark("@@wzzz__benxi-phase") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@wzzz__benxi-phase", 0)
    data.extra_data = data.extra_data or {}
    data.extra_data.wzzz__benxi_triggerable = true
  end,
})

benxi:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player == target and (data.extra_data or {}).wzzz__benxi_triggerable and player:hasSkill(benxi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@wzzz__benxi-phase")
    local tos = table.filter(data:getExtraTargets(), function (p)
      return player:distanceTo(p) == 1
    end)
    if #tos == 0 then return false end
    tos = room:askToChoosePlayers(player, {
      targets = tos,
      min_num = 1,
      max_num = n,
      prompt = "#wzzz__benxi-choose:::"..data.card:toLogString()..":"..tostring(n),
      skill_name = benxi.name,
      cancelable = true
    })
    if #tos > 0 then
      table.forEach(tos, function (p)
        data:addTarget(p)
      end)
    end
  end,
})

benxi:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player == target and (data.extra_data or {}).wzzz__benxi_triggerable and data.damageDealt and player:hasSkill(benxi.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(player:getMark("@wzzz__benxi-phase"), benxi.name)
  end,
})

benxi:addEffect("distance", {
  correct_func = function(self, from, to)
    return -from:getMark("@wzzz__benxi-phase")
  end,
})

benxi:addLoseEffect(function(self, player)
  local room = player.room
  room:setPlayerMark(player, "@wzzz__benxi-phase", 0)
  room:setPlayerMark(player, "@@wzzz__benxi-phase", 0)
end)

return benxi
