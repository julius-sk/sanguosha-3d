
local fudu = fk.CreateSkill {
  name = "fudu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["fudu"] = "服毒",
  [":fudu"] = "锁定技，其他角色使用【桃】时，你令另一名其他角色失去1点体力。",

  ["#fudu-choose"] = "服毒：令另一名其他角色失去1点体力",

  ["$fudu"] = "服药止血，反被毒伤。",
}

fudu:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(fudu.name) and
      data.card.trueName == "peach" and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p ~= target
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = room:getOtherPlayers(player, false)
    table.removeOne(targets, target)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#fudu-choose",
      skill_name = fudu.name,
      cancelable = false,
    })[1]
    room:loseHp(to, 1, fudu.name, player)
  end,
})

fudu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 1,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:loseHp(p, 1, fudu.name, ai.player)
      end,
    })
  end,
})

return fudu
