
local niepan = fk.CreateSkill {
  name = "sx__niepan",
}

Fk:loadTranslationTable{
  ["sx__niepan"] = "涅槃",
  [":sx__niepan"] = "限定技，当你处于濒死状态时，你可以弃置你的区域里的所有牌，然后复原你的武将牌，摸三张牌，将体力回复至3点。",
}

niepan:addEffect(fk.AskForPeaches, {
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(niepan.name) and player.dying and
      player:usedSkillTimes(niepan.name, Player.HistoryRound) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:throwAllCards("hej")
    if player.dead then return end
    player:reset()
    if player.dead then return end
    player:drawCards(3, niepan.name)
    if player.dead or player.hp > 2 then return end
    room:recover{
      who = player,
      num = 3 - player.hp,
      recoverBy = player,
      skillName = niepan.name,
    }
  end,
})

niepan:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return niepan
