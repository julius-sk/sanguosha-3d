
local fengliang = fk.CreateSkill {
  name = "wzzz__fengliang",
  tags = { Skill.Wake },
  related_skills = { "m_ex__tiaoxin" },
}

Fk:loadTranslationTable{
  ["wzzz__fengliang"] = "逢亮",
  [":wzzz__fengliang"] = "觉醒技，当你进入濒死状态时，你减1点体力上限并将体力回复至2点，然后获得〖挑衅〗并"..
  "<a href=':wzzz__kunfen_inner'>修改〖困奋〗</a>。",

  ["$wzzz__fengliang1"] = "得遇丞相，再生之德！",
  ["$wzzz__fengliang2"] = "丞相大义，维岂有不从之理？",
}

fengliang:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fengliang.name) and
      player:usedSkillTimes(fengliang.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player.dying
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, -1)
    if player.dead then return end
    if player.hp < 2 then
      room:recover{
        who = player,
        num = 2 - player.hp,
        recoverBy = player,
        skillName = fengliang.name,
      }
      if player.dead then return end
    end
    room:handleAddLoseSkills(player, "m_ex__tiaoxin")
    if player:hasSkill("wzzz__kunfen", true) then
      room:setPlayerMark(player, "wzzz__kunfen", 1)
    end
  end,
})

return fengliang
