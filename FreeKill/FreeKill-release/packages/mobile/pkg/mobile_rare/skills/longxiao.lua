
local longxiao = fk.CreateSkill {
  name = "longxiao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["longxiao"] = "陇骁",
  [":longxiao"] = "锁定技，一名角色的体力上限变化时，你摸一张牌；你对已损失体力值小于你的角色使用牌无次数限制。",

  ["$longxiao1"] = "寒风复卷陇上，兴兵又叩潼关！",
  ["$longxiao2"] = "夜雪映吾素铠，西风传吾军威！",
}

longxiao:addEffect(fk.MaxHpChanged, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(longxiao.name)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, longxiao.name)
  end,
})

longxiao:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:hasSkill(longxiao.name) and card and to and
      to:getLostHp() < player:getLostHp()
  end,
})

return longxiao
