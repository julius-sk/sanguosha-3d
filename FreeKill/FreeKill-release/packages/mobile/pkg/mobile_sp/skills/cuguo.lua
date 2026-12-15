
local cuguo = fk.CreateSkill {
  name = "mobile__cuguo",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mobile__cuguo"] = "蹙国",
  [":mobile__cuguo"] = "锁定技，你使用伤害牌指定目标后，弃置你与所有目标角色的点数最大的手牌，若弃置了点数小于此牌的牌，此牌额外结算一次。",

  ["$mobile__cuguo1"] = "",
  ["$mobile__cuguo2"] = "",
}

cuguo:addEffect(fk.TargetSpecified, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(cuguo.name) and
      data.card.damage_type ~= nil and data.firstTarget and
      table.contains(player:getTableMark(cuguo.name), data.card.trueName) and
      (not player:isKongcheng() or
      table.find(data.use.tos, function (p)
        return not p:isKongcheng()
      end))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.simpleClone(data.use.tos)
    table.insertIfNeed(targets, player)
    room:sortByAction(targets)
    local yes = false
    for _, p in ipairs(targets) do
      local card = table.find(p:getCardIds("h"), function (id)
        return table.every(p:getCardIds("h"), function (id2)
          return Fk:getCardById(id).number >= Fk:getCardById(id2).number
        end) and not player:prohibitDiscard(id)
      end)
      if card then
        if Fk:getCardById(card).number < data.card.number then
          yes = true
        end
        room:throwCard(card, cuguo.name, p, player)
      end
    end
    if yes then
      data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
    end
  end,
})

cuguo:addAcquireEffect(function (self, player, is_start, src)
  local names = {}
  for _, name in ipairs(Fk:getAllCardNames("btd", true)) do
    if Fk:cloneCard(name).damage_type ~= nil then
      table.insert(names, name)
    end
  end
  player.room:setPlayerMark(player, cuguo.name, names)
end)

return cuguo
