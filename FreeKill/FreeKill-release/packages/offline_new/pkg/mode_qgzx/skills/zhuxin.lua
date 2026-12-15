
local zhuxin = fk.CreateSkill {
  name = "zhuxin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["zhuxin"] = "诛心",
  [":zhuxin"] = "锁定技，你死亡时，你令场上体力最少的一名其他角色受到2点伤害。",

  ["#zhuxin-choose"] = "诛心：令一名体力最少的其他角色受到2点伤害",

  ["$zhuxin"] = "诛人心魄，灭人心智。",
}

zhuxin:addEffect(fk.Death, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuxin.name, false, true) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return table.every(room:getOtherPlayers(player, false), function (q)
        return p.hp <= q.hp
      end)
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#zhuxin-choose",
      skill_name = zhuxin.name,
      cancelable = false,
    })[1]
    room:damage{
      to = to,
      damage = 2,
      skillName = zhuxin.name,
    }
  end,
})

zhuxin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 1,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:damage({
          to = p,
          damage = 2,
          skillName = self.skill_name,
        })
      end,
    })
  end,
})

return zhuxin
