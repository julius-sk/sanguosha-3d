
local skill = fk.CreateSkill {
  name = "#abdication_edict_skill",
  attached_equip = "abdication_edict",
}

skill:addAuxActiveSkill("#abdication_edict_active", {
  min_card_num = 0,
  max_card_num = 1,
  target_num = 0,
  interaction = function (self, player)
    local choices = {}
    if not player:isNude() then
      table.insert(choices, "abdication_edict_give")
    end
    if not self.to:isNude() then
      table.insert(choices, "abdication_edict_ask")
    end
    return UI.OptionBox { options = choices, all_options = { "abdication_edict_give", "abdication_edict_ask" }, direct_send = true }
  end,
  card_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_cards > 0 then
      return { "abdication_edict_give" }
    else
      if self.to:isNude() then
        return {}
      else
        return { "abdication_edict_ask" }
      end
    end
  end,
})

skill:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(skill.name) and player.room:getCurrent() then
      local room = player.room
      local event_id = player:getMark("abdication_edict-turn")
      if event_id == 0 then
        room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
          if table.find(e.data, function(move)
            return move.to and move.to ~= player and move.to ~= room:getCurrent() and move.toArea == Card.PlayerHand
          end) then
            event_id = e.id
            room:setPlayerMark(player, "abdication_edict-turn", event_id)
            return true
          end
        end, Player.HistoryTurn)
      end
      if event_id == room.logic:getCurrentEvent().id then
        for _, move in ipairs(data) do
          if move.to and move.to ~= player and move.to ~= room:getCurrent() and move.toArea == Card.PlayerHand then
            if not move.to:isNude() or (not move.to.dead and not player:isNude()) then
              event:setCostData(self, { tos = { move.to } })
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#abdication_edict_active",
      prompt = "#abdication_edict-invoke::"..to.id,
      extra_data = {
        to = to,
      }
    })
    if success and dat then
      event:setCostData(self, { tos = { to }, cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local card = event:getCostData(self).cards or {}
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonGive, skill.name, nil, false, player)
    else
      card = room:askToCards(to, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = skill.name,
        prompt = "#abdication_edict-give:"..player.id,
        cancelable = false,
      })
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, skill.name, nil, false, to)
    end
  end,
})

return skill
