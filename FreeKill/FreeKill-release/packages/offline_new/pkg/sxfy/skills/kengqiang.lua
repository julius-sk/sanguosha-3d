local kengqiang = fk.CreateSkill {
  name = "sxfy__kengqiang",
}

Fk:loadTranslationTable{
  ["sxfy__kengqiang"] = "铿锵",
  [":sxfy__kengqiang"] = "每回合限一次，当你使用伤害牌时，你可以选择一项：1.摸两张牌；2.失去1点体力令此牌伤害基数+1。",

  ["sxfy__kengqiang_loseHp"] = "失去1点体力令此牌伤害+1",
}

kengqiang:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  times = function(self, player)
    return 1 - player:usedSkillTimes(kengqiang.name)
  end,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      data.card.is_damage_card and
      player:hasSkill(kengqiang.name) and
      player:usedSkillTimes(kengqiang.name) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw2", "sxfy__kengqiang_loseHp", "Cancel" }

    local choice = room:askToChoice(
      player,
      {
        choices = choices,
        skill_name = kengqiang.name,
      }
    )
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local choice = event:getCostData(self).choice

    if choice == "draw2" then
      player:drawCards(2, kengqiang.name)
    else
      player.room:loseHp(player, 1)
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
  end,
})

return kengqiang
