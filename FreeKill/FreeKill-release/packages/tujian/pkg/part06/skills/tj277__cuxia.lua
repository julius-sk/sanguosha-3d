-- General: tj277__yanliang (颜良)  Skill: tj277__cuxia (促狭)
-- adapted from tenyear/tenyear_star/skills/cuxia.lua
local cuxia = fk.CreateSkill {
  name = "tj277__cuxia",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj277__cuxia"] = "促狭",
  [":tj277__cuxia"] = "锁定技，体力值大于你或本轮对你造成过伤害的其他角色对你使用牌时，随机弃置一张手牌，若皆满足，则你摸一张牌。",

}

cuxia:addEffect(fk.CardUsing, {
  can_trigger = function(self, event, target, player, data)
    return
      target ~= player and
      player:hasSkill(cuxia.name) and
      table.contains(data.tos, player) and
      (
        target.hp > player.hp or
        table.contains(player:getTableMark("tj277__cuxia_record-round-nolear"), target.id)
      )
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local allChecked = target.hp > player.hp and
      table.contains(player:getTableMark("tj277__cuxia_record-round-nolear"), target.id)

    if target:isAlive() then
      local toThrow = table.filter(target:getCardIds("h"), function(id)
        return not target:prohibitDiscard(id)
      end)

      if #toThrow > 0 then
        room:throwCard(room:tableRandomPick(toThrow), cuxia.name, target, target)
      end
    end

    if allChecked and player:isAlive() then
      player:drawCards(1, cuxia.name)
    end
  end,
})

cuxia:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return
      target ~= nil and target ~= player and
      player:hasSkill(cuxia.name, true) and
      data.to == player and
      not table.contains(player:getTableMark("tj277__cuxia_record-round-nolear"), target.id)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMark(player, "tj277__cuxia_record-round-nolear", target.id)
  end,
})

cuxia:addAcquireEffect(function(self, player, isStart)
  if not isStart then
    local room = player.room
    room.logic:getActualDamageEvents(1, function(e)
      local damage = e.data
      if damage.to == player and damage.from and damage.from ~= player then
        room:addTableMarkIfNeed(player, "tj277__cuxia_record-round-nolear", damage.from.id)
      end
    end, Player.HistoryRound)
  end
end)

return cuxia
