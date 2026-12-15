
local renshi = fk.CreateSkill {
  name = "wzzz__renshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__renshi"] = "仁释",
  [":wzzz__renshi"] = "锁定技，当你每回合第一次受到【杀】造成的伤害时，若你已受伤，你令此伤害-1并获得之，然后减1点体力上限。",

  ["$wzzz__renshi1"] = "柿子虽甜，我儿也不可贪多。",
  ["$wzzz__renshi2"] = "再不好好吃饭，为娘可要生气了。",
}

renshi:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(renshi.name) and
      data.card and data.card.trueName == "slash" and player:isWounded() then
      local damage_events = player.room.logic:getEventsOfScope(GameEvent.Damage, 1, function (e)
        local damage = e.data
        return damage.to == player and damage.card and damage.card.trueName == "slash"
      end, Player.HistoryTurn)
      return #damage_events == 1 and damage_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:changeDamage(-1)
    if room:getCardArea(data.card) == Card.Processing then
      room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, renshi.name, nil, false, player)
    end
    if not player.dead then
      room:changeMaxHp(player, -1)
    end
  end,
})

return renshi
