local huanhuo = fk.CreateSkill {
  name = "ofl__huanhuo",
}

Fk:loadTranslationTable{
  ["ofl__huanhuo"] = "幻惑",
  [":ofl__huanhuo"] = "每轮开始时，你摸两张牌，然后弃置至多两张牌并选择等量名其他角色。"..
  "其下回合出牌阶段每使用一张牌后弃置一张牌，直到其使用了两张牌后。",

  ["#ofl__huanhuo-choose"] = "幻惑：请弃置至多两张牌并选择等量其他角色",
  ["@ofl__huanhuo"] = "幻惑",

  ["$ofl__huanhuo1"] = "死生幻化，诸相由心，何不早登极乐之境？",
  ["$ofl__huanhuo2"] = "艳色空花，浮生焦谷。将军，你着相了。",
}

huanhuo:addEffect(fk.RoundStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huanhuo.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, huanhuo.name)
    if #room:getOtherPlayers(player, false) == 0 or player:isNude() then return end

    local tos, cards = room:askToChooseCardsAndPlayers(player,{
      min_num = 1,
      max_num = 2,
      min_card_num = 1,
      max_card_num = 2,
      targets = room:getOtherPlayers(player, false),
      skill_name = huanhuo.name,
      will_throw = true,
      equal = true,
      prompt = "#ofl__huanhuo-choose",
    })
    room:throwCard(cards, huanhuo.name, player, player)
    for _, p in ipairs(tos) do
      room:addPlayerMark(p, "@ofl__huanhuo", 2)
    end
  end,
})

huanhuo:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@ofl__huanhuo") > 0 and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@ofl__huanhuo", 1)
    room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = huanhuo.name,
      cancelable = false,
    })
  end,
})

huanhuo:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@ofl__huanhuo") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@ofl__huanhuo", 0)
  end,
})

return huanhuo
