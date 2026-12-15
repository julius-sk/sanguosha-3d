
local zaoxian = fk.CreateSkill {
  name = "ofl_shi__zaoxian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_shi__zaoxian"] = "凿险",
  [":ofl_shi__zaoxian"] = "锁定技，一名角色的回合结束时，若你拥有技能〖屯田〗，且你拥有0或3点蓄力点，你获得一枚“峥嵘”标记。",

  ["@ofl_shi__zhengrong"] = "峥嵘",

  ["$ofl_shi__zaoxian1"] = "乘胜进击，一鼓作气。",
  ["$ofl_shi__zaoxian2"] = "未建破蜀之功，何惧丧身之险？",
}

zaoxian:addEffect(fk.TurnEnd, {
  anim_type = "special",
  priority = 2,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zaoxian.name) and player:hasSkill("ofl_shi__zaoxian", true) and
      (player:getMark("skill_charge") == 0 or player:getMark("skill_charge") == 3)
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@ofl_shi__zhengrong", 1)
  end,
})

zaoxian:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@ofl_shi__zhengrong", 0)
end)

return zaoxian
