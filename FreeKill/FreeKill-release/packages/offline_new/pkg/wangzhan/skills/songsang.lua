
local songsang = fk.CreateSkill {
  name = "wzzz__songsang",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__songsang"] = "送丧",
  [":wzzz__songsang"] = "限定技，当一名角色死亡时，你可以加1点体力上限并回复1点体力。",

  ["$wzzz__songsang1"] = "公瑾新丧，我当扶灵而还。",
  ["$wzzz__songsang2"] = "昔人乘鹤去，我执魂幡来。",
}

songsang:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(songsang.name) and player:usedSkillTimes(songsang.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skill_name = songsang.name,
    }
  end,
})

return songsang
