local yuqi = fk.CreateSkill {
  name = "sxfy__yuqi",
}

Fk:loadTranslationTable{
  ["sxfy__yuqi"] = "隅泣",
  [":sxfy__yuqi"] = "与你距离小于等于你当前体力值的角色受到伤害后，你令其摸一张牌。",

  ["#sxfy__yuqi-invoke"] = "隅泣：你可以令 %dest 摸一张牌",
}

yuqi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuqi.name) and not target.dead and
      target:compareDistance(player, player.hp, "<=")
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = yuqi.name,
      prompt = "#sxfy__yuqi-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target }})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    target:drawCards(1, yuqi.name)
  end,
})

return yuqi
