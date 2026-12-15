
local kuangbi = fk.CreateSkill {
  name = "wzzz__kuangbi",
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__kuangbi_1v2"
    else
      return "wzzz__kuangbi_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__kuangbi"] = "匡弼",
  [":wzzz__kuangbi"] = "游戏开始时或出牌阶段限一次，你可以选择一名有牌的其他角色，其将一至三张牌（游戏开始时改为一至两张牌）扣置于你的武将牌上。"..
  "然后你可以令其摸等量的牌。准备阶段，你获得你武将牌上的牌。<br>"..
  "若为团队模式，删除时机“游戏开始时”。",

  [":wzzz__kuangbi_1v2"] = "出牌阶段限一次，你可以选择一名有牌的其他角色，其将一至三张牌（游戏开始时改为一至两张牌）扣置于你的武将牌上。"..
  "然后你可以令其摸等量的牌。准备阶段，你获得你武将牌上的牌。",
  [":wzzz__kuangbi_role"] = "游戏开始时或出牌阶段限一次，你可以选择一名有牌的其他角色，其将一至三张牌（游戏开始时改为一至两张牌）扣置于你的武将牌上。"..
  "然后你可以令其摸等量的牌。准备阶段，你获得你武将牌上的牌。",

  ["#wzzz__kuangbi"] = "匡弼：令一名角色将至多%arg张牌置为“匡弼”牌，你可以令其摸等量牌",
  ["#wzzz__kuangbi-ask"] = "匡弼：将至多%arg张牌置为 %src 的“匡弼”牌",
  ["#wzzz__kuangbi-draw"] = "匡弼：是否令 %dest 摸%arg张牌？",
  ["$wzzz__kuangbi"] = "匡弼",

  ["$wzzz__kuangbi1"] = "此政令，关乎万千百姓，切不可草率。",
  ["$wzzz__kuangbi2"] = "父亲的过错，将由我来修正！",
}

kuangbi:addEffect("active", {
  anim_type = "control",
  prompt = "#wzzz__kuangbi:::3",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(kuangbi.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and not to_select:isNude()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = room:askToCards(target, {
      skill_name = kuangbi.name,
      include_equip = true,
      min_num = 1,
      max_num = player.phase == Player.Play and 3 or 2,
      prompt = "#wzzz__kuangbi-ask:"..player.id,
      cancelable = false,
    })
    player:addToPile("$wzzz__kuangbi", cards, false, kuangbi.name, target)
    if not player.dead and not target.dead and
      room:askToSkillInvoke(player, {
        skill_name = kuangbi.name,
        prompt = "#wzzz__kuangbi-draw::"..target.id..":"..#cards,
      }) then
      target:drawCards(#cards, kuangbi.name)
    end
  end,
})

kuangbi:addEffect(fk.GameStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(kuangbi.name) and
      not (player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode")) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isNude()
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isNude()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__kuangbi:::2",
      skill_name = kuangbi.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local skill = Fk.skills[kuangbi.name]
    skill:onUse(player.room, {
      from = player,
      tos = event:getCostData(self).tos,
    })
  end,
})

kuangbi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuangbi.name) and player.phase == Player.Start and
      #player:getPile("$wzzz__kuangbi") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(player:getPile("$wzzz__kuangbi"), Card.PlayerHand, player, fk.ReasonJustMove, kuangbi.name, nil, false, player)
  end,
})

return kuangbi
