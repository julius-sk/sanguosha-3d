
local tishen = fk.CreateSkill{
  name = "wzzz__tishen",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__tishen"] = "替身",
  [":wzzz__tishen"] = "限定技，准备阶段，你可以将体力回复至体力上限并摸X张牌（X为你回复的体力值），"..
  "然后<a href=':wzzz__paoxiao_inner'>修改〖咆哮〗</a>。",

  ["#wzzz__tishen-invoke"] = "替身：你可以回复%arg点体力并摸%arg张牌，修改“咆哮”",

  ["$wzzz__tishen1"] = "老贼无谋，吾必擒之！",
  ["$wzzz__tishen2"] = "凭计胜汝，燕人岂是可欺？",
}

tishen:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tishen.name) and player.phase == Player.Start and
      player:usedSkillTimes(tishen.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local maxHp = player.maxHp - player.hp
    return player.room:askToSkillInvoke(player, {
      skill_name = tishen.name,
      prompt = "#wzzz__tishen-invoke:::"..maxHp,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player.maxHp - player.hp
    if n > 0 then
      room:recover{
        who = player,
        num = n,
        recoverBy = player,
        skillName = tishen.name,
      }
      if not player.dead then
        player:drawCards(n, tishen.name)
      end
    end
    if player:hasSkill("wzzz__paoxiao", true) then
      room:setPlayerMark(player, "wzzz__paoxiao", 1)
    end
  end,
})

return tishen
