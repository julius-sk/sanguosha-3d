
local taohuan = fk.CreateSkill {
  name = "mini__taohuan",
}

Fk:loadTranslationTable{
  ["mini__taohuan"] = "韬环",
  [":mini__taohuan"] = "你的回合内，不处于连环状态的角色受到属性伤害时，此伤害+1。准备阶段，你可以选择一名角色，"..
  "从其开始的X名不处于连环状态的角色依次选择是否进入连环状态（X为其体力值）。",

  ["#mini__taohuan-choose"] = "韬环：选择一名角色，从其开始的角色选择是否进入连环状态",
  ["#mini__taohuan-ask"] = "韬环：是否进入连环状态？",

  ["$mini__taohuan1"] = "",
  ["$mini__taohuan2"] = "",
}

taohuan:addEffect(fk.DamageInflicted, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(taohuan.name) and player.room:getCurrent() == player and
      data.damageType ~= fk.NormalDamage and not target.chained
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

taohuan:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(taohuan.name) and player.phase == Player.Start and
      table.find(player.room.alive_players, function (p)
        return not p.chained
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#mini__taohuan-choose",
      skill_name = taohuan.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local n = to.hp
    local p = to
    if n < 1 then return end
    while n > 0 do
      if not p.chained and not p.dead then
        room:doIndicate(player, { p })
        n = n - 1
        if room:askToSkillInvoke(p, {
          skill_name = taohuan.name,
          prompt = "#mini__taohuan-ask",
        }) then
          p:setChainState(true)
        end
        p = p.next
        if p == to then return end
      end
    end
  end,
})

return taohuan
