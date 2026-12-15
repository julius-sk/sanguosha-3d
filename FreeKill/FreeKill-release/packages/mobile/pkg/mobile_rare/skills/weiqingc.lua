
local weiqingc = fk.CreateSkill {
  name = "weiqingc",
}

Fk:loadTranslationTable{
  ["weiqingc"] = "维清",
  [":weiqingc"] = "有角色翻面后，或首次使用非转化、非虚拟的普通锦囊牌后，你摸一张牌。"..
  "出牌阶段限一次，你可以从游戏内获得一名角色本局使用的首张非转化、非虚拟的普通锦囊牌，" ..
  "然后你可以翻面并令你本回合使用♣牌无距离次数限制。",

  ["#weiqingc"] = "维清：获得一名角色本局使用的首张普通锦囊牌",
  ["#weiqingc-turnover"] = "维清：你可以翻面，令你本回合使用♣牌无距离次数限制",
  ["@@weiqingc-turn"] = "维清",

  ["$weiqingc1"] = "展毫锋兮如嚆矢，陈思宥于滥觞。",
  ["$weiqingc2"] = "渡日月兮穿山海，望故城作今墟。",
  ["$weiqingc3"] = "欲通雅理实丽，效吾万一便可。",
  ["$weiqingc4"] = "搦素笔尽作兮，唯存前梦一晌。",
  ["$weiqingc5"] = "竭心力展思兮，竟逐残镜碎月。",
  ["$weiqingc6"] = "盖九州之华藻兮，越吾身之拘囚！",
  ["$weiqingc7"] = "凭词华之愆殃兮，冕文冠于千秋！",
  ["$weiqingc8"] = "前朝从明临高门，宇内肃恭。",
  ["$weiqingc9"] = "昔日洛水共仙游，步履凌波。",
  ["$weiqingc10"] = "莫忧寿尽荣止，谁堪望吾行尘？",
}

weiqingc:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#weiqingc",
  card_num = 1,
  target_num = 0,
  expand_pile = function (self, player)
    local cards = {}
    for _, id in pairs(player:getTableMark(weiqingc.name)) do
      if not table.contains({ Card.Void, Card.PlayerSpecial, Card.Unknown }, Fk:currentRoom():getCardArea(id)) and
        not table.contains(player:getCardIds("h"), id) then
        table.insertIfNeed(cards, id)
      end
    end
    return cards
  end,
  can_use = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and
      player:getMark(weiqingc.name) ~= 0
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return #selected == 0 and not table.contains(player:getCardIds("h"), to_select) and
      Fk:getCardById(to_select, true):isCommonTrick()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:moveCardTo(effect.cards, Card.PlayerHand, player, fk.ReasonPrey, weiqingc.name, nil, false, player)
    if player.dead then return end
    if room:askToSkillInvoke(player, {
      skill_name = weiqingc.name,
      prompt = "#weiqingc-turnover",
    }) then
      room:setPlayerMark(player, "@@weiqingc-turn", 1)
      player:turnOver()
    end
  end
})

weiqingc:addEffect(fk.TurnedOver, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(weiqingc.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, weiqingc.name)
  end,
})

weiqingc:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(weiqingc.name) and
      data.extra_data and data.extra_data.weiqingc
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, weiqingc.name)
  end,

  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(weiqingc.name, true) and
      player:getTableMark(weiqingc.name)[target] == nil and
      data.card:isCommonTrick() and not data.card:isVirtual()
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    data.extra_data.weiqingc = true
    local mark = player:getTableMark(weiqingc.name)
    mark[target] = data.card.id
    room:setPlayerMark(player, weiqingc.name, mark)
  end,
})

weiqingc:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and card:matchPattern(".|.|club") and player:getMark("@@weiqingc-turn") > 0
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and card:matchPattern(".|.|club") and player:getMark("@@weiqingc-turn") > 0
  end,
})

weiqingc:addAcquireEffect(function (self, player, is_start, src)
  if not is_start then
    local room = player.room
    local mark = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      local use = e.data
      if use.from and mark[use.from] == nil and
        use.card:isCommonTrick() and not use.card:isVirtual() then
        mark[use.from] = use.card.id
      end
    end, Player.HistoryGame)
    room:setPlayerMark(player, weiqingc.name, mark)
  end
end)

return weiqingc
