local chengming = fk.CreateSkill {
  name = "wd__chengming"
}

Fk:loadTranslationTable{
  ['wd__chengming'] = '承命',
  [':wd__chengming'] = '限定技，当你处于濒死状态时，你可以将武将牌恢复至初始状态，回复体力至2点并摸两张牌，然后将〖奋慨〗改为锁定技，“攻击范围内”改成“距离不大于1”。'
}

chengming:addEffect(fk.AskForPeaches, {
  can_trigger = function(self, event, target, player)
    return target == player and player:hasSkill(chengming.name) and player.dying and player:usedSkillTimes(chengming.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player)
    if not player.faceup then
      player:turnOver()
    end
    if player.chained then
      player:setChainState(false)
    end
    player.room:recover({
      who = player,
      num = 2 - player.hp,
      recoverBy = player,
      skill_name = chengming.name
    })
    player:drawCards(2, chengming.name)
  end,
})

return chengming
