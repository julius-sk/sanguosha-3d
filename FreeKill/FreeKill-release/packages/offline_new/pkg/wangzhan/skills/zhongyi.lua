
local zhongyi = fk.CreateSkill {
  name = "wzzz__zhongyi",
  tags = { Skill.Limited },
  dynamic_desc = function (self, player, lang)
    if player:getMark(self.name) > 0 then
      return "wzzz__zhongyi_inner"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__zhongyi"] = "忠义",
  [":wzzz__zhongyi"] = "限定技，出牌阶段，你可以将一张红色牌置于武将牌上，若你有“忠义”牌，己方角色使用【杀】造成的伤害+1，"..
  "你的下个准备阶段移去“忠义”牌。<br>当己方角色杀死一名角色后，你复原并<a href=':wzzz__zhongyi_inner'>修改此技能</a>。",

  [":wzzz__zhongyi_inner"] = "己方其他角色使用【杀】造成的伤害+1。",

  ["#wzzz__zhongyi"] = "忠义：将一张红色牌置于武将牌上，友方使用【杀】伤害+1",

  ["$wzzz__zhongyi1"] = "长刀偃月，誓诛奸贼，以报桃园之义。",
  ["$wzzz__zhongyi2"] = "忠义为本，所向披靡，赤胆可昭日月。",
}

zhongyi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#wzzz__zhongyi",
  target_num = 0,
  card_num = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryGame) == 0 and player:getMark(zhongyi.name) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return Fk:getCardById(to_select).color == Card.Red
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:addToPile(zhongyi.name, effect.cards, true, zhongyi.name, player)
  end,
})

zhongyi:addEffect(fk.DamageCaused, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if target and (#player:getPile(zhongyi.name) > 0 or player:getMark(zhongyi.name) > 0) and
      data.card and data.card.trueName == "slash" and
      target:isFriend(player) and not data.chain then
      if target == player then
        return player:getMark(zhongyi.name) == 0
      else
        return true
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:broadcastSkillInvoke(zhongyi.name)
    player.room:notifySkillInvoked(player, self.name, "offensive")
    data:changeDamage(1)
  end,
})

zhongyi:addEffect(fk.EventPhaseStart, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Start and #player:getPile(zhongyi.name) > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(player:getPile(zhongyi.name), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, zhongyi.name, nil, true, player)
  end,
})

zhongyi:addEffect(fk.Deathed, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhongyi.name, true) and
      data.killer and player:isFriend(data.killer)
  end,
  on_use = function (self, event, target, player, data)
    player:setSkillUseHistory(zhongyi.name, 0, Player.HistoryGame)
    player.room:setPlayerMark(player, zhongyi.name, 1)
  end,
})

return zhongyi
