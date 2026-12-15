
local leizhou = fk.CreateSkill {
  name = "leizhou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["leizhou"] = "雷咒",
  [":leizhou"] = "锁定技，准备阶段，你对一名其他角色造成1点雷电伤害。",

  ["#leizhou-choose"] = "雷咒：对一名其他角色造成1点雷电伤害",

  ["$leizhou"] = "想出此阵？不要妄想。",
}

leizhou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(leizhou.name) and player.phase == Player.Start and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#leizhou-choose",
      skill_name = leizhou.name,
      cancelable = false,
    })[1]
    room:damage{
      from = player,
      to = to,
      damage = 1,
      damageType = fk.ThunderDamage,
      skillName = leizhou.name,
    }
  end,
})

leizhou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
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
          damageType = fk.ThunderDamage,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return leizhou
