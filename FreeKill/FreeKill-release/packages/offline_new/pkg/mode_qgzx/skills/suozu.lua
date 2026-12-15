
local suozu = fk.CreateSkill {
  name = "suozu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["suozu"] = "锁足",
  [":suozu"] = "锁定技，准备阶段，你令所有其他角色横置。你造成属性伤害时，你将此伤害改为火焰或雷电伤害。",

  ["#suozu-choice"] = "锁足：将你对 %dest 造成的伤害修改为火焰或雷电伤害",

  ["$suozu"] = "困其身，锁其足。",
}

suozu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(suozu.name) and player.phase == Player.Start and
      #player.room:getOtherPlayers(player, false) > 0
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

suozu:addEffect(fk.PreDamage, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(suozu.name) and
      data.damageType ~= fk.NormalDamage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "fire_damage", "thunder_damage" },
      skill_name = suozu.name,
      prompt = "#suozu-choice::"..data.to.id,
    })
    data.damageType = choice == "fire_damage" and fk.FireDamage or fk.ThunderDamage
  end,
})

return suozu
