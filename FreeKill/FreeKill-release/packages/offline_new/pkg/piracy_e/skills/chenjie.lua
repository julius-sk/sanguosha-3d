
local chenjie = fk.CreateSkill {
  name = "ofl__chenjie",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__chenjie"] = "臣节",
  [":ofl__chenjie"] = "锁定技，一名成为过〖蹒襄〗目标的角色死亡后，你获得伤害来源所有手牌，且其本轮不能使用牌指定你为目标。",
}

chenjie:addEffect(fk.Deathed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chenjie.name) and
      table.contains(player:getTableMark("ofl__panxiang_targets"), target) and
      data.damage and data.damage.from and not data.damage.from.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.damage.from } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "ofl__chenjie-round", data.damage.from)
    if not data.damage.from:isKongcheng() then
      room:moveCardTo(data.damage.from:getCardIds("h"), Card.PlayerHand, player, fk.ReasonPrey, chenjie.name, nil, false, player)
    end
  end,
})

chenjie:addEffect("prohibit", {
  is_prohibited = function (self, from, to, card)
    return to and card and table.contains(to:getTableMark("ofl__chenjie-round"), from)
  end,
})

return chenjie
