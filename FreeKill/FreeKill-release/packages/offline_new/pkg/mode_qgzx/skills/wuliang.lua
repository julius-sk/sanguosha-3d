
local wuliang = fk.CreateSkill({
  name = "wuliang",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["wuliang"] = "无量",
  [":wuliang"] = "锁定技，你登场时额外摸四张牌；结束阶段，你摸两张牌；回合开始时，若你当前体力小于3，则回复至3。",

  ["$wuliang"] = "无量劫难，众生度尽。",
}

wuliang:addEffect(fk.DrawInitialCards, {
  anim_type = "drawcard",
  on_use = function (self, event, target, player, data)
    data.num = data.num + 4
  end,
})

wuliang:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wuliang.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, wuliang.name)
  end,
})

wuliang:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wuliang.name) and
      player:isWounded() and player.hp < 3
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 3 - player.hp,
      recoverBy = player,
      skillName = wuliang.name,
    }
  end,
})

return wuliang
