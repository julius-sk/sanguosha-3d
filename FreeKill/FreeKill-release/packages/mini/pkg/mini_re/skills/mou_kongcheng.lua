local mouKongcheng = fk.CreateSkill({
  name = "mini_mou__kongcheng",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["mini_mou__kongcheng"] = "空城",
  [":mini_mou__kongcheng"] = "锁定技，当你受到伤害时，你判定，若点数小于等于X，则〖观星〗观看牌数-1，伤害-1，"..
  "反之伤害+1。（X为〖观星〗观看牌数）",

  ["$mini_mou__kongcheng1"] = "一曲高山流水，还请诸位静听。",
  ["$mini_mou__kongcheng2"] = "我城中并无一兵一卒。",
}

mouKongcheng:addEffect(fk.DamageInflicted, {
  mute = true,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = mouKongcheng.name
    local room = player.room
    player:broadcastSkillInvoke(skillName)
    local n = player:getMark("@mini_mou__guanxing_cards")
    local pattern = n >= 1 and ".|1~"..n or "FuckYoka"
    local judge = { ---@class JudgeData
      who = player,
      reason = skillName,
      pattern = pattern,
    }
    room:judge(judge)
    if judge:matchPattern() then
      room:notifySkillInvoked(player, skillName, "defensive")
      room:removePlayerMark(player, "@mini_mou__guanxing_cards", 1)
      data:changeDamage(-1)
    else
      room:notifySkillInvoked(player, skillName, "negative")
      data:changeDamage(1)
    end
  end,
})

return mouKongcheng
