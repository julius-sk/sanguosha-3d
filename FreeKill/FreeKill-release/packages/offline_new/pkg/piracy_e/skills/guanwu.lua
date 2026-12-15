
local guanwu = fk.CreateSkill {
  name = "ofl__guanwu",
  tags = { Skill.Compulsory },
  related_skills = { "ex__wusheng" },
}

Fk:loadTranslationTable {
  ["ofl__guanwu"] = "冠武",
  [":ofl__guanwu"] = "锁定技，回合开始时，你从场上、弃牌堆、牌堆中获得【青龙偃月刀】，然后你获得〖武圣〗。"..
  "本轮内你每使用两张【杀】，你的【杀】伤害+1。",

  ["$ofl__guanwu1"] = "可叹幕中客难解天机，怎知此去江山付劫灰。",
  ["$ofl__guanwu2"] = "恩义重千钧，直教将军卸鞍甲，壮士掷头颅。",
}

guanwu:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guanwu.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local moves = {}
    local cards = table.filter(table.connect(room.draw_pile, room.discard_pile), function(id)
      return Fk:getCardById(id).name == "blade"
    end)
    if #cards > 0 then
      table.insert(moves, {
        ids = cards,
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonPrey,
        moveVisible = true,
        skillName = guanwu.name,
      })
    end
    for _, p in ipairs(room:getAlivePlayers()) do
      cards = table.filter(p:getCardIds("ej"), function(id)
        return Fk:getCardById(id).name == "blade"
      end)
      if #cards > 0 then
        table.insert(moves, {
          ids = cards,
          from = p,
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonPrey,
          moveVisible = true,
          skillName = guanwu.name,
        })
      end
    end
    if next(moves) then
      room:moveCards(table.unpack(moves))
    end
    if not player.dead then
      room:handleAddLoseSkills(player, "ex__wusheng")
    end
  end,
})

guanwu:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guanwu.name) and
      data.card and data.card.trueName == "slash" and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 2, function(e)
        return e.data.from == player and e.data.card.trueName == "slash"
      end, Player.HistoryRound) > 1
  end,
  on_use = function(self, event, target, player, data)
    local n = #player.room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
      return e.data.from == player and e.data.card.trueName == "slash"
    end, Player.HistoryRound)
    data.damage = (data.damage or 0) + (n // 2)
  end,
})


return guanwu
