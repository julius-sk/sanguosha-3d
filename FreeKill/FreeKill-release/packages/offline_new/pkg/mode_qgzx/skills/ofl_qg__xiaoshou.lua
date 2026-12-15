
local xiaoshou = fk.CreateSkill {
  name = "ofl_qg__xiaoshou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__xiaoshou"] = "枭首",
  [":ofl_qg__xiaoshou"] = "锁定技，准备阶段，你对一名体力值大于等于你的敌方角色造成2点伤害。",

  ["#ofl_qg__xiaoshou-choose"] = "枭首：对一名敌方角色造成2点伤害",
}

xiaoshou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiaoshou.name) and player.phase == Player.Start and
      table.find(player:getEnemies(), function (p)
        return p.hp >= player.hp
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(player:getEnemies(), function (p)
      return p.hp >= player.hp
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#ofl_qg__xiaoshou-choose",
      skill_name = xiaoshou.name,
      cancelable = false,
    })[1]
    room:damage{
      from = player,
      to = to,
      damage = 2,
      skillName = xiaoshou.name,
    }
  end,
})

xiaoshou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 1,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:damage({
          from = ai.player,
          to = p,
          damage = 2,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return xiaoshou
