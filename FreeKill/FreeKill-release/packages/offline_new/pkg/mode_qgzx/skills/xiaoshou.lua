
local xiaoshou = fk.CreateSkill {
  name = "xiaoshou",
}

Fk:loadTranslationTable{
  ["xiaoshou"] = "枭首",
  [":xiaoshou"] = "结束阶段，你可以对体力不小于你的一名其他角色造成3点伤害。",

  ["#xiaoshou-choose"] = "枭首：你可以对一名角色造成3点伤害",
}

xiaoshou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiaoshou.name) and player.phase == Player.Finish and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p.hp >= player.hp
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p.hp >= player.hp
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#xiaoshou-choose",
      skill_name = xiaoshou.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:damage{
      from = player,
      to = event:getCostData(self).tos[1],
      damage = 3,
      skillName = xiaoshou.name,
    }
  end,
})

xiaoshou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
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
          damage = 3,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return xiaoshou
