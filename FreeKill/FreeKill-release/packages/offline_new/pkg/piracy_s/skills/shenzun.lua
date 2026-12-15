local shenzun = fk.CreateSkill {
  name = "ofl__shenzun",
}

Fk:loadTranslationTable {
  ["ofl__shenzun"] = "神尊",
  [":ofl__shenzun"] = "当你造成伤害时，若受伤角色与你势力不同，你可以弃置一张牌，令此伤害+1且此牌不计次数。",

  ["#ofl__shenzun-invoke"] = "神尊：你可以弃置一张牌，令你对 %dest 造成的伤害+1且此牌不计次数",
}

shenzun:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shenzun.name) and
        not player:isNude() and data.to.kingdom ~= player.kingdom
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = shenzun.name,
      cancelable = true,
      prompt = "#ofl__shenzun-invoke::" .. data.to.id,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { data.to }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:changeDamage(1)
    if data.card then
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event and not use_event.data.extraUse then
        use_event.data.extraUse = true
        player:addCardUseHistory(data.card.trueName, -1)
      end
    end
    room:throwCard(event:getCostData(self).cards, shenzun.name, player, player)
  end,
})

return shenzun
