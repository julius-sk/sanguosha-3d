
local guixi = fk.CreateSkill {
  name = "ofl_qg__guixi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__guixi"] = "鬼吸",
  [":ofl_qg__guixi"] = "锁定技，当你受到伤害后，你进行一次判定，若结果为<font color='red'>♥</font>，你回复1点体力；"..
  "若结果不为<font color='red'>♥</font>，你失去1点体力。",
}

guixi:addEffect(fk.Damaged, {
  anim_type = "defensive",
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = guixi.name,
      pattern = ".|.|heart",
    }
    room:judge(judge)
    if player.dead then return end
    if judge:matchPattern() then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = guixi.name,
      }
    else
      room:loseHp(player, 1, guixi.name)
    end
  end,
})

return guixi
