
local zhitian = fk.CreateSkill {
  name = "wzzz__zhitian",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__zhitian"] = "知天",
  [":wzzz__zhitian"] = "限定技，出牌阶段，你可以获得所有“星”，然后可以弃置你装备区里的武器牌，"..
  "若“星”数量不小于X，则本回合当你装备区没有武器牌时，你视为装备【诸葛连弩】（X为5，角色数为2时改为3）。",

  ["#wzzz__zhitian"] = "知天：你可以获得所有“星”",
  ["#wzzz__zhitian-discard"] = "知天：是否弃置你装备区的武器牌？",

  ["$wzzz__zhitian1"] = "天火熊熊，再兴炎汉国祚！",
  ["$wzzz__zhitian2"] = "地火愔愔，燎尽不臣之贼！",
}

zhitian:addEffect("active", {
  anim_type = "offensive",
  prompt = "#wzzz__zhitian",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(zhitian.name, Player.HistoryGame) == 0 and
      #player:getPile("$wzzz__star") > 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    if #player:getPile("$wzzz__star") >= (#room.alive_players <= 2 and 3 or 5) then
      room:setPlayerMark(player, "wzzz__zhitian-turn", 1)
    end
    room:moveCardTo(player:getPile("$wzzz__star"), Card.PlayerHand, player, fk.ReasonJustMove, zhitian.name, nil, false, player)
    if #player:getEquipCards(Card.SubtypeWeapon) > 0 and
      room:askToSkillInvoke(player, {
        skill_name = zhitian.name,
        prompt = "#wzzz__zhitian-discard",
      }) then
      room:throwCard(player:getEquipCards(Card.SubtypeWeapon), zhitian.name, player, player)
    end
  end,
})

zhitian:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return player:getMark("wzzz__zhitian-turn") > 0 and #player:getEquipCards(Card.SubtypeWeapon) == 0 and
      card and card.trueName == "slash" and scope == Player.HistoryPhase
  end,
})

zhitian:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("wzzz__zhitian-turn") > 0 and #player:getEquipCards(Card.SubtypeWeapon) == 0 and
      player.phase == Player.Play and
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

return zhitian
