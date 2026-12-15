
local ranjin = fk.CreateSkill{
  name = "ofl2__ranjin",
}

Fk:loadTranslationTable{
  ["ofl2__ranjin"] = "燃尽",
  [":ofl2__ranjin"] = "回合开始时，你可以横置任意名角色，然后选择一项：1.摸未横置角色数的牌；2.对一名未横置角色造成你体力值的火焰伤害。",

  ["#ofl2__ranjin-choose"] = "燃尽：横置任意名角色，然后选择一项",
  ["#ofl2__ranjin-damage"] = "燃尽：对一名未横置角色造成%arg点火焰伤害，或点“取消”摸%arg2张牌",
}

ranjin:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(ranjin.name) and
      table.find(player.room:getAlivePlayers(false), function(p)
        return not p.chained
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function(p)
      return not p.chained
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = #targets,
      targets = targets,
      skill_name = ranjin.name,
      prompt = "#ofl2__ranjin-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    for _, p in ipairs(tos) do
      if not p.dead then
        p:setChainState(true)
      end
    end
    if player.dead then return end
    local targets = table.filter(room:getAlivePlayers(false), function(p)
      return not p.chained
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = ranjin.name,
      prompt = "#ofl2__ranjin-damage:::"..player.hp..":"..#targets,
      cancelable = true,
    })
    if #to > 0 then
      room:damage{
        from = player,
        to = to[1],
        damage = player.hp,
        damageType = fk.FireDamage,
        skillName = ranjin.name,
      }
    else
      player:drawCards(#targets, ranjin.name)
    end
  end,
})

return ranjin
