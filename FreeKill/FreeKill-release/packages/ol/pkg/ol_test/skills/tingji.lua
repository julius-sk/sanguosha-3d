
local tingji = fk.CreateSkill{
  name = "tingji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tingji"] = "霆击",
  [":tingji"] = "锁定技，回合开始时，你令未受伤的其他角色本回合视为在你攻击范围内，且不能响应牌。",

  ["$tingji1"] = "翦之恶暴，其怒如动发雷殷，当振大汉天声。",
  ["$tingji2"] = "玄岂以一子之命，而纵国贼！",
}

tingji:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(tingji.name) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isWounded()
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      if not p:isWounded() then
        room:setPlayerMark(p, "tingji-turn", 1)
      end
    end
  end,
})

tingji:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player.room:getCurrent() == player and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:getMark("tingji-turn") > 0
      end)
  end,
  on_use = function (self, event, target, player, data)
    for _, p in ipairs(player.room:getOtherPlayers(player, false)) do
      if p:getMark("tingji-turn") > 0 then
        data:setDisresponsive(p)
      end
    end
  end,
})

tingji:addEffect("atkrange", {
  within_func = function (self, from, to)
    if Fk:currentRoom():getCurrent() == from and to:getMark("tingji-turn") > 0 then
      return true
    end
  end,
})

tingji:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    return player:getMark("tingji-turn") > 0 and card and card.is_passive
  end,
})

return tingji
