local pingtao = fk.CreateSkill {
  name = "wzzz__pingtao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["wzzz__pingtao"] = "平讨",
  [":wzzz__pingtao"] = "锁定技，你使用【杀】对目标角色造成伤害时，若该角色没有手牌或拥有〖破虏〗，此伤害+1。",

  ["$wzzz__pingtao1"] = "逐贼至此，必诛之方后快！",
  ["$wzzz__pingtao2"] = "传令所部兵马，定绝董贼后路！",
}

pingtao:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pingtao.name) and
        data.card and data.card.trueName == "slash" and player.room.logic:damageByCardEffect() and
        (data.to:isKongcheng() or data.to:hasSkill("wzzz__polus", true))
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

return pingtao
