local chizu = fk.CreateSkill {
  name = "miniex__chizu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["miniex__chizu"] = "赤族",
  [":miniex__chizu"] = "锁定技，当你使用伤害牌指定目标后，若所有角色均横置，则你受到1点火焰伤害，否则你令一名未横置的角色横置。",

  ["#miniex__chizu-choose"] = "赤族：令一名未横置的角色横置",
}

chizu:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chizu.name) and
      data.card.is_damage_card and data.firstTarget
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = table.filter(room.alive_players, function(p)
      return not p.chained
    end)
    if #to == 0 then
      room:damage {
        from = player,
        to = player,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = chizu.name,
      }
      return
    elseif #to > 1 then
      to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = to,
        skill_name = chizu.name,
        prompt = "#miniex__chizu-choose",
        cancelable = false,
      })
    end
    to = to[1]
    room:doIndicate(player, {to})
    to:setChainState(true)
  end,
})

return chizu
