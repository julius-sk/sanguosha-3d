
local shanbeng = fk.CreateSkill {
  name = "shanbeng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["shanbeng"] = "山崩",
  [":shanbeng"] = "锁定技，你死亡时，你令所有其他角色弃置其装备区里的所有牌。",
}

shanbeng:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shanbeng.name, false, true)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player.room:getOtherPlayers(player) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      p:throwAllCards("e", shanbeng.name)
    end
  end
})

return shanbeng
