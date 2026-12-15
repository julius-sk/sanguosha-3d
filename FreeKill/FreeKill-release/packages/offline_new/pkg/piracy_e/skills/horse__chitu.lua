local chitu = fk.CreateSkill {
  name = "horse__chitu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["horse__chitu"] = "炽突",
  [":horse__chitu"] = "锁定技，当你使用牌造成伤害时，若受伤角色：响应过此牌，此伤害+1；未响应过此牌，你获得其一张手牌。",
}

chitu:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(chitu.name) and data.card then
      local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      if effect_event then
        local dat = effect_event.data
        if #(dat.cardsResponded or {}) > 0 then
          return true
        else
          if #player.room.logic:getEventsByRule(GameEvent.RespondCard, 1, function(e)
            local use = e.data
            return use.responseToEvent == dat and use.from == data.to
          end, nil, Player.HistoryTurn) > 0 then
            return true
          else
            return not data.to:isKongcheng()
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local effect_event = room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
    if effect_event then
      local dat = effect_event.data
      if #(dat.cardsResponded or {}) > 0 then
        data:changeDamage(1)
      else
        if #room.logic:getEventsByRule(GameEvent.RespondCard, 1, function(e)
          local use = e.data
          return use.responseToEvent == dat and use.from == data.to
        end, nil, Player.HistoryTurn) > 0 then
          data:changeDamage(1)
        else
          local card = room:askToChooseCard(player, {
            target = data.to,
            flag = "h",
            skill_name = chitu.name,
          })
          room:obtainCard(player, card, false, fk.ReasonPrey, player, chitu.name)
        end
      end
    end
  end,
})

return chitu
