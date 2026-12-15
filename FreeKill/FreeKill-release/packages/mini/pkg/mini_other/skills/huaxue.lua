
local huaxue = fk.CreateSkill {
  name = "mini__huaxue",
}

Fk:loadTranslationTable{
  ["mini__huaxue"] = "化学",
  [":mini__huaxue"] = "出牌阶段限一次，你可以移去1枚“细胞”并弃置一张牌，对一名其他角色造成1点火属性伤害。",

  ["#mini__huaxue"] = "化学：移去1枚“细胞”并弃置一张牌，对一名其他角色造成1点火属性伤害",
}

huaxue:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mini__huaxue",
  card_num = 1,
  target_num = 1,
  can_use = function (self, player)
    return player:usedSkillTimes(huaxue.name, Player.HistoryPhase) == 0 and
      player:getMark("@mini__shengwu") > 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:removePlayerMark(player, "@mini__shengwu", 1)
    room:throwCard(effect.cards, huaxue.name, player, player)
    if not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = huaxue.name,
      }
    end
  end,
})

return huaxue
