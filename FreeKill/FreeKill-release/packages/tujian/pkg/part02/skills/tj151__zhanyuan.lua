-- General: 花鬘 (tj151__huaman) / Skill: 战缘 (tj151__zhanyuan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhanyuan.lua (FreeKill community package, GPL-3.0)
local tj151__zhanyuan = fk.CreateSkill {
  name = "tj151__zhanyuan",
  tags = { Skill.Wake },
  related_skills = { "tj151__xili" },
}

Fk:loadTranslationTable{
  ["tj151__zhanyuan"] = "战缘",
  [":tj151__zhanyuan"] = "觉醒技，准备阶段，若你因“蛮嗣”累计获得过至少七张牌，你加1点体力上限并回复1点体力。然后你可以与一名其他角色获得技能“系力”。",

  ["#tj151__zhanyuan-choose"] = "战缘：你可以选择一名其他角色，你与其获得“系力”",

}

tj151__zhanyuan:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj151__zhanyuan.name) and
      player.phase == Player.Start and
      player:usedSkillTimes(tj151__zhanyuan.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player:getMark("@tj151__mansi") > 6
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    if player:isWounded() then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj151__zhanyuan.name,
      }
      if player.dead then return end
    end
    local targets = room:getOtherPlayers(player, false)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj151__zhanyuan-choose",
      skill_name = tj151__zhanyuan.name,
      cancelable = true,
    })
    if #to > 0 then
      room:handleAddLoseSkills(player, "tj151__xili")
      room:handleAddLoseSkills(to[1], "tj151__xili")
    end
  end,
})

tj151__zhanyuan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj151__mansi", 0)
end)

return tj151__zhanyuan
