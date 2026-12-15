
local chongwei = fk.CreateSkill {
  name = "ofl__chongwei",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__chongwei"] = "重围",
  [":ofl__chongwei"] = "锁定技，游戏开始时，你令所有其他角色计算与你的距离为1，当你对一名其他角色造成伤害后，改为你计算与其的距离为1。",
}

chongwei:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chongwei.name)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player.room:getOtherPlayers(player) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      room:addTableMark(player, "ofl__chongwei_src", p)
    end
  end,
})

chongwei:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chongwei.name) and
      data.to ~= player and not data.to.dead and
      table.contains(player:getTableMark("ofl__chongwei_src"), data.to)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removeTableMark(player, "ofl__chongwei_src", data.to)
    room:addTableMark(player, "ofl__chongwei_to", data.to)
  end,
})

chongwei:addEffect("distance", {
  fixed_func = function (self, from, to, card)
    if table.contains(to:getTableMark("ofl__chongwei_src"), from) or
      table.contains(from:getTableMark("ofl__chongwei_to"), to) then
      return 1
    end
  end,
})

return chongwei
