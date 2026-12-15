
local xixing = fk.CreateSkill {
  name = "ofl_qg__xixing",
}

Fk:loadTranslationTable{
  ["ofl_qg__xixing"] = "吸星",
  [":ofl_qg__xixing"] = "准备阶段，你可以对任意一名横置的其他角色造成1点雷电伤害，然后你回复1点体力。",

  ["#ofl_qg__xixing-choose"] = "吸星：你可以对一名横置角色造成1点雷电伤害，你回复1点体力",
}

xixing:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xixing.name) and player.phase == Player.Start and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return p.chained
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return p.chained
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = xixing.name,
      prompt = "#xixing-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:damage{
      from = player,
      to = event:getCostData(self).tos[1],
      damage = 1,
      damageType = fk.ThunderDamage,
      skillName = xixing.name,
    }
    if not player.dead then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = xixing.name,
      }
    end
  end,
})

xixing:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:damage({
          from = ai.player,
          to = p,
          damage = 1,
          damageType = fk.ThunderDamage,
          skillName = self.skill_name,
        })
        logic:recover {
          who = ai.player,
          num = 1,
          recoverBy = ai.player,
          skillName = self.skill_name,
        }
      end,
    })
  end,
})

return xixing
