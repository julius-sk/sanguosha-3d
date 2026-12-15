local due = fk.CreateSkill {
  name = "ofl__due",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__due"] = "渡厄",
  [":ofl__due"] = "限定技，当你的体力值变化后，你可以交换你的“神格”和“魔心”的数量。",
}

due:addEffect(fk.HpChanged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(due.name) and
      player:usedSkillTimes(due.name, Player.HistoryGame) == 0 and
      player:getMark("@ofl__shenge") ~= player:getMark("@ofl__moxin")
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n1, n2 = player:getMark("@ofl__shenge"), player:getMark("@ofl__moxin")
    room:setPlayerMark(player, "@ofl__shenge", n2)
    room:setPlayerMark(player, "@ofl__moxin", n1)
  end,
})

return due
