
local niepan = fk.CreateSkill {
  name = "ty_m__niepan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ty_m__niepan"] = "涅槃",
  [":ty_m__niepan"] = "限定技，当你处于濒死状态时，你可以弃置你区域里所有的牌，然后复原武将牌，再摸三张牌，最后回复至3点体力，"..
  "且本回合不能成为其他角色使用牌的目标。",

  ["@@ty_m__niepan-turn"] = "涅槃",

  ["$ty_m__niepan1"] = "凤雏岂能消亡？",
  ["$ty_m__niepan2"] = "浴火重生！",
}

niepan:addEffect(fk.AskForPeaches, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(niepan.name) and player.dying and
      player:usedSkillTimes(niepan.name, Player.HistoryGame) == 0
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
    if player.dead then return end
    room:setPlayerMark(player, "@@ty_m__niepan-turn", 1)
  end,
})

niepan:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return card and to and to:getMark("@@ty_m__niepan-turn") ~= 0 and from ~= to
  end,
})

return niepan
