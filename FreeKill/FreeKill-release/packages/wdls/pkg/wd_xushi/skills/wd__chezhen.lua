local wd__chezhen = fk.CreateSkill {
  name = "wd__chezhen"
}

Fk:loadTranslationTable{
  ['wd__chezhen'] = '车阵',
  [':wd__chezhen'] = '锁定技，若你的装备区内：没有牌，其他角色至你的距离+1；有牌，你至其他角色的距离-1。',
}

wd__chezhen:addEffect('distance', {
  correct_func = function(self, player, from, to)
    if to:hasSkill(skill.name) and #to:getCardIds("e") == 0 then
      return 1
    end
    if from:hasSkill(skill.name) and #from:getCardIds("e") > 0 then
      return -1
    end
    return 0
  end,
})

return wd__chezhen
