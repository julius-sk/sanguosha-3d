
local guili = fk.CreateSkill {
  name = "ofl_evil__guili",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl_evil__guili"] = "鬼枥",
  [":ofl_evil__guili"] = "限定技，当你处于濒死状态时，你可以将体力回复至4点并翻面。",
}

guili:addEffect(fk.AskForPeaches, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guili.name) and
      player.dying and player:usedSkillTimes(guili.name, Player.HistoryGame) == 0 and
      player.hp < 4
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:recover{
      who = player,
      num = 4 - player.hp,
      recoverBy = player,
      skillName = guili.name,
    }
    if not player.dead then
      player:turnOver()
    end
  end,
})

guili:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return guili
