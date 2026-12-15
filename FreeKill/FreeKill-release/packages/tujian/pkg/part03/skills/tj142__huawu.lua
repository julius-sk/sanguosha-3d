-- General: tj142__zhangxingcai (张星彩)  Skill: 花武
-- original

local huawu = fk.CreateSkill {
  name = "tj142__huawu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj142__huawu"] = "花武",
  [":tj142__huawu"] = "锁定技，当你使用单目标牌对一名角色造成伤害时，其本局游戏不能使用和打出和该牌点数相同的牌。",

  ["@tj142__huawu"] = "花武",
}

huawu:addEffect(fk.DamageCaused, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(huawu.name) and data.card and data.card.number > 0 and
      not data.to.dead and not table.contains(data.to:getTableMark("tj142__huawu"), data.card.number) then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local use = use_event.data
        return use.card == data.card and use.from == player and #use.tos == 1
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    room:addTableMarkIfNeed(to, "tj142__huawu", data.card.number)
    local numbers = table.simpleClone(to:getTableMark("tj142__huawu"))
    table.sort(numbers)
    room:setPlayerMark(to, "@tj142__huawu", table.concat(table.map(numbers, function(n)
      return Card:getNumberStr(n)
    end), ""))
  end,
})

huawu:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and card.number > 0 and table.contains(player:getTableMark("tj142__huawu"), card.number)
  end,
  prohibit_response = function(self, player, card)
    return card and card.number > 0 and table.contains(player:getTableMark("tj142__huawu"), card.number)
  end,
})

return huawu
