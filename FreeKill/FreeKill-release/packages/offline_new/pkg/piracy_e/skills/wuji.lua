
local wuji = fk.CreateSkill{
  name = "ofl__wuji",
  tags = { Skill.Wake },
}

Fk:loadTranslationTable{
  ["ofl__wuji"] = "武继",
  [":ofl__wuji"] = "觉醒技，回合结束时，若你本回合造成过至少3点伤害，你增加1点体力上限并失去〖虎啸〗，然后回复1点体力并获得【鬼龙斩月刀】。",

  ["$ofl__wuji1"] = "",
  ["$ofl__wuji2"] = "",
}

wuji:addEffect(fk.TurnEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wuji.name) and
      player:usedSkillTimes(wuji.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    local n = 0
    player.room.logic:getActualDamageEvents(1, function(e)
      local damage = e.data
      n = n + damage.damage
      return n > 2
    end, Player.HistoryTurn)
    return n > 2
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    room:handleAddLoseSkills(player, "-ol__huxiao")
    if player.dead then return end
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = wuji.name,
    }
    if player.dead then return end
    local card = room:printCard("ghost_dragon_blade", Card.Spade, 5)
    room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, wuji.name, nil, true, player)
  end,
})

return wuji
