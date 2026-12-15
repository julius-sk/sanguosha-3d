
local renao = fk.CreateSkill {
  name = "renao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["renao"] = "热恼",
  [":renao"] = "锁定技，你死亡时，你令一名其他角色受到3点火焰伤害。",

  ["#renao-choose"] = "热恼：令一名其他角色受到3点火焰伤害",

  ["$renao"] = "惹恼我的代价，你可承受不起！",
}

renao:addEffect(fk.Death, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(renao.name, false, true) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#renao-choose",
      skill_name = renao.name,
      cancelable = false,
    })[1]
    room:damage{
      to = to,
      damage = 3,
      damageType = fk.FireDamage,
      skillName = renao.name,
    }
  end,
})

renao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 1,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:damage({
          to = p,
          damage = 3,
          damageType = fk.FireDamage,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return renao
