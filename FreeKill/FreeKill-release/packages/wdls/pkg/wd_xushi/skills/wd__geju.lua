local wd__geju = fk.CreateSkill {
  name = "wd__geju"
}

Fk:loadTranslationTable{
  ['wd__geju'] = '割据',
  ['#geju-invoke'] = '割据：你可以摸%arg张牌',
  [':wd__geju'] = '准备阶段，你可以摸X张牌（X为攻击范围内不含有你的势力数）。',
}

wd__geju:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player)
    return target == player and player:hasSkill(wd__geju.name) and player.phase == Player.Start
  end,
  on_cost = function(self, event, target, player)
    local kingdoms = {}
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      table.insertIfNeed(kingdoms, p.kingdom)
    end
    for _, p in ipairs(player.room:getOtherPlayers(player)) do
      if p:inMyAttackRange(player) then
        table.removeOne(kingdoms, p.kingdom)
      end
    end
    if #kingdoms > 0 then
      event:setCostData(self, #kingdoms)
      return player.room:askToSkillInvoke(player, {
        skill_name = wd__geju.name,
        prompt = "#geju-invoke:::"..#kingdoms
      })
    end
  end,
  on_use = function(self, event, target, player)
    local kingdoms_count = event:getCostData(self)
    player:drawCards(kingdoms_count, wd__geju.name)
  end,
})

return wd__geju
