
local bingfeng = fk.CreateSkill {
  name = "bingfeng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["bingfeng"] = "冰封",
  [":bingfeng"] = "锁定技，你死亡时，若杀死你的角色武将牌正面朝上，你令其翻面。",

  ["$bingfeng"] = "接受这寒冰的封冻吧。",
}

bingfeng:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bingfeng.name, false, true) and
      data.killer and not data.killer.dead and data.killer.faceup
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.killer } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    data.killer:turnOver()
  end,
})

return bingfeng
