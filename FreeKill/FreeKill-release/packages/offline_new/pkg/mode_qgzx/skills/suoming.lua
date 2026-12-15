
local suoming = fk.CreateSkill {
  name = "suoming",
}

Fk:loadTranslationTable{
  ["suoming"] = "索命",
  [":suoming"] = "结束阶段，你可以将任意名未被横置的其他角色的武将牌横置。",

  ["#suoming-choose"] = "索命：你可以横置任意名其他角色",
}

suoming:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(suoming.name) and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p.chained
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p.chained
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = #targets,
      targets = targets,
      skill_name = suoming.name,
      prompt = "#suoming-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead and not p.chained then
        p:setChainState(true)
      end
    end
  end,
})

suoming:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  think = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = #ai:getEnabledTargets(),
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:setPlayerProperty(p, "chained", true)
      end,
    })
  end,
})

return suoming
