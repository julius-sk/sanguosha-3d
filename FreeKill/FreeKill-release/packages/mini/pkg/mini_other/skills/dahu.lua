
local dahu = fk.CreateSkill{
  name = "mini__dahu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__dahu"] = "大户",
  [":mini__dahu"] = "锁定技，游戏开始时或摸牌阶段，你多摸X张牌（X为你的体力值）。",

  ["$mini__dahu1"] = "沙某是本地人，想买什么就买什么。",
  ["$mini__dahu2"] = "和我们大户做生意，谁都亏不了。",
}

dahu:addEffect(fk.DrawInitialCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(dahu.name) and
      player.hp > 0
  end,
  on_use = function(self, event, target, player, data)
    data.num = data.num + player.hp
  end,
})

dahu:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(dahu.name) and
      player.hp > 0
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + player.hp
  end,
})

return dahu
