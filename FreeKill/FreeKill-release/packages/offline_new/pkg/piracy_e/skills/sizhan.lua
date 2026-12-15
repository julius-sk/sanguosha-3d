local sizhan = fk.CreateSkill {
  name = "ofl__sizhan",
}

Fk:loadTranslationTable{
  ["ofl__sizhan"] = "死战",
  [":ofl__sizhan"] = "当造成或受到伤害后，你可以与目标或伤害来源拼点，若你赢，你可以令一名角色回复1点体力。",

  ["#ofl__sizhan-invoke"] = "死战：你可以与 %dest 拼点，若赢，你可以令一名角色回复1点体力",
  ["#ofl__sizhan-choose"] = "死战：你可以令一名角色回复1点体力",
}

local spec = {
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = sizhan.name,
      prompt = "#ofl__sizhan-invoke::"..(event == fk.Damaged and data.from or data.to).id,
    }) then
      event:setCostData(self, {tos = {event == fk.Damaged and data.from or data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event == fk.Damaged and data.from or data.to
    local pindian = player:pindian({to}, sizhan.name)
    if pindian.results[to].winner == player then
      if player.dead then return end
      local targets = table.filter(room.alive_players, function(p)
        return p:isWounded()
      end)
      if #targets == 0 then return end
      to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#ofl__sizhan-choose",
        skill_name = sizhan.name,
        cancelable = true,
      })
      if #to > 0 then
        room:recover{
          who = to[1],
          num = 1,
          recoverBy = player,
          skillName = sizhan.name,
        }
      end
    end
  end,
}

sizhan:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(sizhan.name) and
      not data.to.dead and player:canPindian(data.to)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

sizhan:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(sizhan.name) and
      data.from and not data.from.dead and player:canPindian(data.from)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

return sizhan
