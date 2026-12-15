
local kuizhu = fk.CreateSkill {
  name = "ofl_ex__kuizhu",
}

Fk:loadTranslationTable{
  ["ofl_ex__kuizhu"] = "溃诛",
  [":ofl_ex__kuizhu"] = "每阶段结束时，若你本阶段有牌不因使用进入弃牌堆，你可以令一名角色摸等量的牌，或对至多等量名角色各造成1点伤害。",

  ["#ofl_ex__kuizhu-invoke"] = "溃诛：你可以选择一项",
  ["ofl_ex__kuizhu_draw"] = "令一名角色摸%arg张牌",
  ["ofl_ex__kuizhu_damage"] = "对至多%arg名角色各造成1点伤害",
}

kuizhu:addAuxActiveSkill("#ofl_ex__kuizhu_active", {
  interaction = function(self, player)
    return UI.ComboBox { choices = { "ofl_ex__kuizhu_draw:::" .. self.num, "ofl_ex__kuizhu_damage:::" .. self.num }}
  end,
  card_num = 0,
  min_target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    local data = self.interaction.data or ""
    if data:startsWith("ofl_ex__kuizhu_draw") then
      return #selected == 0
    elseif data:startsWith("ofl_ex__kuizhu_damage") then
      return #selected < self.num
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    if self.interaction.data then
      if self.interaction.data:startsWith("ofl_ex__kuizhu_draw") then
        return #selected == 1
      else
        return #selected > 0 and #selected <= self.num
      end
    end
  end,
})

kuizhu:addEffect(fk.EventPhaseEnd, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(kuizhu.name) then
      local n = 0
      player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonUse then
            if move.from == player then
              for _, info in ipairs(move.moveInfo) do
                if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                  n = n + 1
                end
              end
            elseif move.from == nil then
              if move.moveReason == fk.ReasonResponse then
                local parent_event = e.parent
                if parent_event ~= nil then
                  local card_ids = {}
                  if parent_event.event == GameEvent.RespondCard then
                    local use = parent_event.data
                    if use.from == player then
                      parent_event:searchEvents(GameEvent.MoveCards, 1, function(e2)
                        if e2.parent and e2.parent.id == parent_event.id then
                          for _, move2 in ipairs(e2.data) do
                            if move2.from == player and move2.moveReason == fk.ReasonResponse then
                              for _, info in ipairs(move2.moveInfo) do
                                if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                                  table.insertIfNeed(card_ids, info.cardId)
                                end
                              end
                            end
                          end
                        end
                      end)
                    end
                  end
                  if #card_ids > 0 then
                    for _, info in ipairs(move.moveInfo) do
                      if table.contains(card_ids, info.cardId) then
                        n = n + 1
                      end
                    end
                  end
                end
              elseif move.moveReason == fk.ReasonPindian then
                local pindian_event = e:findParent(GameEvent.Pindian)
                if pindian_event then
                  local card_ids = {}
                  pindian_event:searchEvents(GameEvent.MoveCards, 1, function(e2)
                    if e2.parent and e2.parent.id == pindian_event.id then
                      for _, move2 in ipairs(e2.data) do
                        if move2.from == player and move2.moveReason == fk.ReasonPindian and move2.toArea == Card.Processing then
                          for _, info in ipairs(move2.moveInfo) do
                            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                              table.insertIfNeed(card_ids, info.cardId)
                            end
                          end
                        end
                      end
                    end
                  end)
                  if #card_ids > 0 then
                    for _, info in ipairs(move.moveInfo) do
                      if table.contains(card_ids, info.cardId) then
                        n = n + 1
                      end
                    end
                  end
                end
              end
            end
          end
        end
      end, Player.HistoryPhase)
      if n > 0 then
        event:setCostData(self, { extra_data = n })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).extra_data
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl_ex__kuizhu_active",
      prompt = "#ofl_ex__kuizhu-invoke",
      cancelable = true,
      extra_data = {
        num = n,
      }
    })
    if success and dat then
      local tos = dat.targets
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos, choice = dat.interaction, extra_data = n })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(kuizhu.name)
    local targets = event:getCostData(self).tos or {}
    local choice = event:getCostData(self).choice
    if choice:startsWith("ofl_ex__kuizhu_draw") then
      room:notifySkillInvoked(player, kuizhu.name, "support")
      targets[1]:drawCards(event:getCostData(self).extra_data, kuizhu.name)
    else
      room:notifySkillInvoked(player, kuizhu.name, "offensive")
      for _, p in ipairs(targets) do
        if not p.dead then
          room:damage {
            from = player,
            to = p,
            damage = 1,
            skillName = kuizhu.name,
          }
        end
      end
    end
  end,
})

return kuizhu
