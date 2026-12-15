local wd__muyun = fk.CreateSkill {
  name = "wd__muyun"
}

Fk:loadTranslationTable{
  ['wd__muyun'] = '慕云',
  ['#wd__muyun-invoke'] = '慕云：你可以令 %dest 摸一张牌',
  [':wd__muyun'] = '当一名角色于其回合外使用或打出【闪】时，你可以其摸一张牌。',
}

wd__muyun:addEffect(fk.AfterCardUseDeclared, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wd__muyun.name) and data.card.name == "jink" and target.phase == Player.NotActive
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = wd__muyun.name,
      prompt = "#wd__muyun-invoke::"..target.id
    })
  end,
  on_use = function(self, event, target, player, data)
    target:drawCards(1, wd__muyun.name)
  end,
})

wd__muyun:addEffect(fk.CardResponding, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wd__muyun.name) and data.card.name == "jink" and target.phase == Player.NotActive
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = wd__muyun.name,
      prompt = "#wd__muyun-invoke::"..target.id
    })
  end,
  on_use = function(self, event, target, player, data)
    target:drawCards(1, wd__muyun.name)
  end,
})

return wd__muyun
