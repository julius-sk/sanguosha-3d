
local qiliu = fk.CreateSkill{
  name = "qiliu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["qiliu"] = "泣留",
  [":qiliu"] = "锁定技，你每轮首次因〖照抚〗失去所有手牌后，摸一张牌。"..
  "你于回合外对其他角色使用【桃】后，其本回合下次受到伤害时，防止之且此技能本轮失效。",

  ["@@qiliu-turn"] = "泣留",

  ["$qiliu1"] = "若吾在场，必救吾儿出围！",
  ["$qiliu2"] = "痛贯心扉，吾恨不能替吾儿一死！",
  ["$qiliu3"] = "为尽云雨之欢而失一子，曹公真丈夫也！",
  ["$qiliu4"] = "吾儿命贱，岂堪比汝一夜春宵！",
  ["$qiliu5"] = "天何不杀汝，反杀吾儿！",
  ["$qiliu6"] = "吾儿枯骨犹在淯水，汝有何颜面率军独还！",
}

qiliu:addEffect(fk.CardUseFinished, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qiliu.name) and
      data.card.trueName == "peach" and player.room:getCurrent() ~= player and
      table.find(data.tos, function (p)
        return p ~= player and not p.dead
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(data.tos) do
      if p ~= player and not p.dead then
        room:addTableMarkIfNeed(p, "@@qiliu-turn", player)
      end
    end
  end,
})

qiliu:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qiliu.name) and
      table.contains(target:getTableMark("@@qiliu-turn"), player)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removeTableMark(target, "@@qiliu-turn", player)
    data:preventDamage()
    room:invalidateSkill(player, qiliu.name, "-round")
  end,
})

qiliu:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(qiliu.name) and
      player:isKongcheng() and
      player:usedEffectTimes(self.name, Player.HistoryRound) == 0 then
      for _, move in ipairs(data) do
        if move.from == player and move.skillName == "zhaofud" and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, qiliu.name)
  end,
})

return qiliu
