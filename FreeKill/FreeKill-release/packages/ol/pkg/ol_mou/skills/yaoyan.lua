
local yaoyan = fk.CreateSkill{
  name = "ol__yaoyan",
}

Fk:loadTranslationTable{
  ["ol__yaoyan"] = "邀宴",
  [":ol__yaoyan"] = "出牌阶段限一次，你可以与一名其他角色同时选择弃置至少X张牌，然后依次视为使用一张无距离次数限制的【酒】或【杀】"..
  "（X为本回合各自使用牌的数量+1）。若因此使用牌指定的目标相同，你将手牌摸至体力上限，并失去1点体力或体力上限，"..
  "将此技能改为本阶段限两次。",

  ["#ol__yaoyan"] = "邀宴：选择一名有牌的其他角色",
  ["#ol__yaoyan-ask"] = "邀宴：弃置至少%arg张牌并选择视为使用【酒】或【杀】",
  ["ol__yaoyan_choice"] = "视为使用【%arg】",
  ["#ol__yaoyan-slash"] = "邀宴：选择视为使用【杀】的目标角色",

  ["$ol__yaoyan1"] = "",
  ["$ol__yaoyan2"] = "",
}

yaoyan:addAuxActiveSkill("#yaoyan_active", {
  min_card_num = function(self, player)
    return self.min_num
  end,
  max_card_num = math.huge,
  card_filter = function(self, player, to_select, selected)
    return not player:prohibitDiscard(to_select)
  end,
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    local options, all_options = {}, { "ol__yaoyan_choice:::slash", "ol__yaoyan_choice:::analeptic" }
    if #selected_cards >= self:getMinCardNum(player) then
      options = all_options
    end
    return UI.OptionBox { options = options, all_options = all_options }
  end,
  target_num = 0,
  target_filter = Util.FalseFunc,
})

yaoyan:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ol__yaoyan",
  card_num = 0,
  target_num = 1,
  max_phase_use_time = function(self, player)
    return 1 + player:getMark("ol__yaoyan-phase")
  end,
  can_use = function(self, player)
    return not player:isNude()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isNude()
  end,
  target_tip = function(self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    return tostring(1 + #to_select:getTableMark("UseCardRecord-turn"))
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local skillName = yaoyan.name
    local players = {} ---@type ServerPlayer[]
    local ret = {}
    local all_players = table.filter({ player, target }, function(p)
      return p:isAlive() and not p:isNude()
    end)
    for _, p in ipairs(all_players) do
      local x = 1 + #p:getTableMark("UseCardRecord-turn")
      local cards = {}
      for _, id in ipairs(p:getCardIds("he")) do
        if not p:prohibitDiscard(id) then
          table.insert(cards, id)
          if #cards >= x then
            break
          end
        end
      end
      if #cards > 0 then
        table.insert(players, p)
        ret[p] = cards
      end
    end

    if #players == 0 then return end

    local req = Request:new(players, "AskForUseActiveSkill")
    req.focus_text = skillName
    req.focus_players = all_players
    for _, p in ipairs(players) do
      local x = #ret[p]
      req:setData(p, {
        "#yaoyan_active",
        "#ol__yaoyan-ask:::" .. x,
        false,
        { min_num = x },
      })
      req:setDefaultReply(p, {
        card = {
          subcards = ret[p]
        },
        interaction_data = "ol__yaoyan_choice:::analeptic",
      })
    end
    req:ask()
    local moveInfos = {}
    for _, p in ipairs(players) do
      local result = req:getResult(p)
      local ids = result.card.subcards
      table.insert(moveInfos, {
        ids = ids,
        from = p,
        toArea = Card.DiscardPile,
        moveReason = fk.ReasonDiscard,
        proposer = p,
        skillName = skillName
      })
    end

    if #moveInfos > 0 then
      room:moveCards(table.unpack(moveInfos))
    end

    local tos = {}
    for _, p in ipairs(players) do
      if not p.dead then
        local result = req:getResult(p)
        local choice = result.interaction_data
        if choice == "ol__yaoyan_choice:::slash" then
          local card = Fk:cloneCard("slash", nil, nil, skillName)
          local tos1 = card:getAvailableTargets(p, { bypass_distances = true, bypass_times = true })
          if #tos1 > 0 then
            tos1 = room:askToChoosePlayers(p, {
              min_num = 1,
              max_num = 1,
              targets = tos1,
              skill_name = skillName,
              prompt = "#ol__yaoyan-slash",
              cancelable = false,
            })
            table.insert(tos, tos1[1])
            room:useCard {
              from = p,
              tos = tos1,
              card = card,
              extraUse = true
            }
          end
        else
          local card = Fk:cloneCard("analeptic", nil, nil, skillName)
          if p:canUseTo(card, p, { bypass_distances = true, bypass_times = true }) then
            table.insert(tos, p)
            room:useCard {
              from = p,
              tos = { p },
              card = card,
              extraUse = true
            }
          end
        end
      end
    end

    if not player.dead and #tos == 2 and tos[1] == tos[2] then
      local choice = room:askToChoice(player, {
        choices = { "loseHp", "loseMaxHp" },
        skill_name = skillName,
      })
      if player.maxHp > player:getHandcardNum() then
        player:drawCards(player.maxHp - player:getHandcardNum(), skillName)
        if player.dead then return end
      end
      if choice == "loseMaxHp" then
        room:changeMaxHp(player, -1)
      else
        room:loseHp(player, 1, skillName)
      end
      if player:hasSkill(skillName, true) then
        room:setPlayerMark(player, "ol__yaoyan-phase", 1)
      end
    end
  end,
}, { check_effect_limit = true })

yaoyan:addAcquireEffect(function(self, player, is_start, src)
  local room = player.room
  if not room:hasSkill("#UseCardRecoder") then
    room:addSkill("#UseCardRecoder")
  end

  if player.phase == Player.Play then
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      if e.data.from:getMark("UseCardRecord-turn") == 0 then
        room:addTableMark(e.data.from, "UseCardRecord-turn", e.data.card)
      end
    end, Player.HistoryTurn)
  end
end)

yaoyan:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "ol__yaoyan-phase", 0)
end)

return yaoyan
