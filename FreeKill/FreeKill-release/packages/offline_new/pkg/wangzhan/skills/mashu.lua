
local mashu = fk.CreateSkill{
  name = "wzzz__mashu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__mashu"] = "马术",
  [":wzzz__mashu"] = "锁定技，你计算与其他角色的距离-1；当你使用坐骑牌或失去装备区里的坐骑牌时，你摸一张牌。",
}

mashu:addEffect("distance", {
  correct_func = function(self, from, to)
    if from:hasSkill(mashu.name) then
      return -1
    end
  end,
})

mashu:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(mashu.name) and
      (data.card.sub_type == Card.SubtypeOffensiveRide or data.card.sub_type == Card.SubtypeDefensiveRide)
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, mashu.name)
  end,
})

mashu:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(mashu.name) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip and
              (info.beforeCard.sub_type == Card.SubtypeOffensiveRide or
              info.beforeCard.sub_type == Card.SubtypeDefensiveRide) then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, mashu.name)
  end,
})

return mashu
