local wd__jimeng = fk.CreateSkill {
  name = "wd__jimeng"
}

Fk:loadTranslationTable{
  ['wd__jimeng'] = '激猛',
  ['@wd__jimeng-phase'] = '激猛',
  [':wd__jimeng'] = '锁定技，当你于出牌阶段内使用牌结算结束后，若此牌造成过伤害，你摸X张牌，然后若X大于你的体力值，你失去1点体力（X为你此阶段发动〖激猛〗的次数）。',
}

wd__jimeng:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__jimeng) and player.phase == Player.Play and data.damageDealt
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@wd__jimeng-phase", 1)
    local n = player:usedSkillTimes(wd__jimeng.name, Player.HistoryPhase)
    player:drawCards(n, wd__jimeng.name)
    if n > player.hp then
      room:loseHp(player, 1, wd__jimeng.name)
    end
  end,
})

return wd__jimeng
