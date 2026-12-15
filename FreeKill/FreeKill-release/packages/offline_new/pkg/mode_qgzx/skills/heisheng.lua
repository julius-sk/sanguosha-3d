
local heisheng = fk.CreateSkill {
  name = "heisheng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["heisheng"] = "黑绳",
  [":heisheng"] = "锁定技，你死亡时，横置场上所有角色。",

  ["$heisheng"] = "此绳索，是你无法逃脱的噩梦。",
}

heisheng:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(heisheng.name, false, true)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player.room:getOtherPlayers(player) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead and not p.chained then
        p:setChainState(true)
      end
    end
  end,
})

return heisheng
