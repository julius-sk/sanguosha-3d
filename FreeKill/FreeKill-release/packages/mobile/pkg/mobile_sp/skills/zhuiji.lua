
local zhuiji = fk.CreateSkill{
  name = "mobile__zhuiji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mobile__zhuiji"] = "追击",
  [":mobile__zhuiji"] = "锁定技，你计算与体力值小于等于你的角色的距离视为1；你使用【杀】指定目标后，弃置目标角色所有与之花色相同的牌。",

  ["$mobile__zhuiji1"] = "",
  ["$mobile__zhuiji2"] = "",
}

zhuiji:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuiji.name) and
      data.card.trueName == "slash" and not data.to:isNude()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(data.to:getCardIds("he"), function (id)
      return Fk:getCardById(id).suit == data.card.suit and not player:prohibitDiscard(id)
    end)
    room:throwCard(cards, zhuiji.name, data.to, player)
  end,
})

zhuiji:addEffect("distance", {
  fixed_func = function(self, from, to)
    if from:hasSkill(zhuiji.name) and from.hp >= to.hp then
      return 1
    end
  end,
})

return zhuiji
