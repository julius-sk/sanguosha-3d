local tanchi = fk.CreateSkill {
  name = "mini__tanchi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__tanchi"] = "贪吃",
  [":mini__tanchi"] = "锁定技，当你对自己使用一张非装备牌后，本回合你的手牌上限与使用【杀】的次数上限均+1（至多+3）。"..
  "出牌阶段结束时，若你此阶段使用【杀】的次数达到上限，你将手牌摸至手牌上限（至多摸五张）。",

  ["@mini__tanchi-turn"] = "贪吃",

  ["$mini__tanchi1"] = "你考太学，我烤地瓜。",
  ["$mini__tanchi2"] = "月亮不睡我不睡，我是人间小美味。",
}

tanchi:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tanchi.name) and
      table.contains(data.tos, player) and data.card.type ~= Card.TypeEquip and player:getMark("@mini__tanchi-turn") < 3
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@mini__tanchi-turn", 1)
  end,
})

tanchi:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tanchi.name) and player.phase == Player.Play and
      player:getHandcardNum() < player:getMaxCards() then
      local card = Fk:cloneCard("slash")
      local skill = card.skill
      local n = skill:getMaxUseTime(player, Player.HistoryPhase, card, nil)
      return n == nil or math.max(player:usedCardTimes("slash", Player.HistoryPhase), 0)
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(math.min(player:getMaxCards() - player:getHandcardNum(), 5), tanchi.name)
  end,
})

tanchi:addEffect("maxcards", {
  correct_func = function (self, player)
    return player:getMark("@mini__tanchi-turn")
  end,
})

tanchi:addEffect("targetmod", {
  residue_func = function (self, player, skill, scope, card, to)
    if card and card.trueName == "slash" then
      return player:getMark("@mini__tanchi-turn")
    end
  end,
})

return tanchi
