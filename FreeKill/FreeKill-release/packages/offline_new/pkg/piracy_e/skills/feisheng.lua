local feisheng = fk.CreateSkill {
  name = "feisheng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["feisheng"] = "飞升",
  [":feisheng"] = "锁定技，每个回合结束时，若你本回合受到过至少2点伤害，你减2点体力上限且于本回合结束时进行一个额外回合。"
}

feisheng:addEffect(fk.TurnEnd, {
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(feisheng.name) then
      return false
    end

    local damage = 0
    return #player.room.logic:getActualDamageEvents(1, function(e)
      if e.data.to == player then
        damage = damage + e.data.damage
        if damage > 1 then
          return true
        end
      end
    end) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -2)
    if player:isAlive() then
      player:gainAnExtraTurn(true, feisheng.name)
    end
  end,
})

return feisheng
