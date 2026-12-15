
local fanshi = fk.CreateSkill {
  name = "ofl_qg__fanshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__fanshi"] = "反噬",
  [":ofl_qg__fanshi"] = "锁定技，你受到伤害后，若不为你本回合首次受到伤害，则你对一名敌方角色造成1点伤害。",

  ["#ofl_qg__fanshi-choose"] = "反噬：对一名敌方角色造成1点伤害",

  ["$ofl_qg__fanshi"] = "敢忤逆我，你是不知道真正的代价。",
}

fanshi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(fanshi.name) and #player:getEnemies() > 0 then
      local damage_event = player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.to == player
      end)[1]
      return not (damage_event and damage_event.data == data)
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = player:getEnemies(),
      min_num = 1,
      max_num = 1,
      prompt = "#ofl_qg__fanshi-choose",
      skill_name = fanshi.name,
      cancelable = false,
    })[1]
    room:damage{
      from = player,
      to = to,
      damage = 1,
      skillName = fanshi.name,
    }
  end,
})

fanshi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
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
          damage = 1,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return fanshi
