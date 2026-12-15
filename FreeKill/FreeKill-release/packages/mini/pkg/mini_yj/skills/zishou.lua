local zishou = fk.CreateSkill {
  name = "mini_ex__zishou",
}

Fk:loadTranslationTable{
  ["mini_ex__zishou"] = "自守",
  [":mini_ex__zishou"] = "摸牌阶段，你可以多摸三张牌。若如此做，本回合你不能对体力值不大于你的角色使用【杀】。",

  ["$mini_ex__zishou1"] = "守荆襄之地，安一方之民。",
  ["$mini_ex__zishou2"] = "吾坐居九郡足矣，岂可别图？",
}

zishou:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zishou.name) and player.phase == Player.Draw
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 3
  end,
})

zishou:addEffect("prohibit", {
  is_prohibited = function (self, from, to, card)
    if from and from:usedSkillTimes(zishou.name, Player.HistoryTurn) > 0 and card and card.trueName == "slash" then
      return to.hp <= from.hp
    end
  end,
})

return zishou
