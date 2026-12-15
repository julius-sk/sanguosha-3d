
local duanyang = fk.CreateSkill {
  name = "ofl_shi__duanyang",
}

Fk:loadTranslationTable{
  ["ofl_shi__duanyang"] = "断鞅",
  [":ofl_shi__duanyang"] = "每阶段限一次，当你的手牌不因使用而进入弃牌堆时，你可以将其中任意张伤害牌置于你的武将牌上，" ..
  "并于本阶段结束时使用之。你以此法使用的牌造成伤害后，你可以重铸受伤角色区域里的至多两张牌，然后你摸四张牌。",

  ["$ofl_shi__duanyang"] = "断鞅",
  ["#ofl_shi__duanyang-ask"] = "断鞅：你可以将其中任意张伤害牌置于你的武将牌上，本阶段结束时使用之",
  ["#ofl_shi__duanyang-choose"] = "断鞅：你可以重铸 %dest 区域内至多两张牌",

  ["$ofl_shi__duanyang1"] = "众士向前，退者立斩。",
  ["$ofl_shi__duanyang2"] = "大胆竖子，安敢乱我军心。",
  ["$ofl_shi__duanyang3"] = "诸将所为甚是得当，吾安可不赏？",
}

duanyang:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(duanyang.name) and player:usedSkillTimes(duanyang.name, Player.HistoryPhase) == 0 then
      local room = player.room
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonUse then
          if move.from == player then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand and Fk:getCardById(info.cardId).is_damage_card and
                table.contains(room.discard_pile, info.cardId) then
                return true
              end
            end
          else
            local use_event = room.logic:getCurrentEvent().parent
            local cardIds = {}
            if use_event ~= nil then
              if use_event.event == GameEvent.RespondCard then
                local use = use_event.data
                if use.from == player then
                  cardIds = room:getSubcardsByRule(use.card)
                end
              end
            end
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.Processing and
                table.contains(cardIds, info.cardId) and
                Fk:getCardById(info.cardId).is_damage_card and
                table.contains(room.discard_pile, info.cardId) then
                return true
              end
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = duanyang.name,
      prompt = "#ofl_shi__duanyang-ask",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and move.moveReason ~= fk.ReasonUse then
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand and Fk:getCardById(info.cardId).is_damage_card and
              table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(cards, info.cardId)
            end
          end
        else
          local parent_event = room.logic:getCurrentEvent().parent
          if parent_event ~= nil then
            local use_event = parent_event.parent
            local cardIds = {}
            if use_event ~= nil then
              if use_event.event == GameEvent.RespondCard then
                local use = use_event.data
                if use.from == player then
                  cardIds = room:getSubcardsByRule(use.card)
                end
              end
            end
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.Processing and
                table.contains(cardIds, info.cardId) and
                Fk:getCardById(info.cardId).trueName == "slash" and
                table.contains(room.discard_pile, info.cardId) then
                table.insertIfNeed(cards, info.cardId)
              end
            end
          end
        end
      end
    end
    if #cards > 1 then
      cards, _ = room:askToChooseCardsAndChoice(player, {
        cards = cards,
        min_num = 1,
        max_num = #cards,
        skill_name = duanyang.name,
        prompt = "#ofl_shi__duanyang-ask",
        cancel_choices = { "get_all" }
      })
    end
    player:addToPile("$ofl_shi__duanyang", cards, true, duanyang.name, player)
  end,
})

duanyang:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return #player:getPile("$ofl_shi__duanyang") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    while #player:getPile("$ofl_shi__duanyang") > 0 do
      local id = player:getPile("$ofl_shi__duanyang")[1]
      local use = room:askToUseRealCard(player, {
        pattern = { id },
        expand_pile = "$ofl_shi__duanyang",
        skill_name = duanyang.name,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
        cancelable = false,
        skip = true,
      })
      if use then
        use.extra_data = use.extra_data or {}
        use.extra_data.ofl_shi__duanyang = player
        room:useCard(use)
      else
        room:moveCardTo(id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, duanyang.name, nil, true, player)
      end
    end
  end,
})

duanyang:addEffect(fk.Damage, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead and
      data.card and not data.to:isAllNude() then
      local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
      return effect_event and (effect_event.data.extra_data or {}).ofl_shi__duanyang == player
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = room:askToChooseCards(player, {
      min = 0,
      max = 2,
      flag = "hej",
      target = data.to,
      skill_name = duanyang.name,
      prompt = "#ofl_shi__duanyang-choose::" .. data.to.id,
    })
    if #ids > 0 then
      room:recastCard(ids, data.to, duanyang.name)
      if not player.dead then
        player:drawCards(4, duanyang.name)
      end
    end
  end,
})

return duanyang
