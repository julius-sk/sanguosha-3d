
local kujiu = fk.CreateSkill {
  name = "kujiu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["kujiu"] = "苦酒",
  [":kujiu"] = "锁定技，其他角色准备阶段，你令其失去1点体力，然后该角色视为使用一张【酒】。",

  ["$kujiu"] = "此酒虽苦，酒效不减。",
}

kujiu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(kujiu.name) and target.phase == Player.Start and
      not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:loseHp(target, 1, kujiu.name, player)
    if target.dead then return end
    room:useVirtualCard("analeptic", nil, target, target, kujiu.name, false)
  end,
})

return kujiu
