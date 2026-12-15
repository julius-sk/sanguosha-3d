
local runwei = fk.CreateSkill {
  name = "ofl_shi__runwei",
}

Fk:loadTranslationTable{
  ["ofl_shi__runwei"] = "润微",
  [":ofl_shi__runwei"] = "出牌阶段限两次，你可以展示牌堆顶的至多五张牌，然后选择一名角色令其执行一项："..
  "1.获得其中一种颜色的所有牌；2.获得其中一种类型的所有牌。",

  ["#ofl_shi__runwei"] = "润微：展示牌堆顶至多%arg张牌，令一名角色获得其中一种颜色或类型的牌",
  ["#ofl_shi__runwei-choose"] = "润微：令一名角色获得其中一种颜色或类型的牌",

  ["$ofl_shi__runwei1"] = "以妾身微躯，亦可奉叔妹无虞。",
  ["$ofl_shi__runwei2"] = "妾力虽微，然足以挑一肩家计。",
  ["$ofl_shi__runwei3"] = "君等困顿未解，我岂可半途而废？",
  ["$ofl_shi__runwei4"] = "有舍有得，此固自然之理。",
}

runwei:addAuxActiveSkill("#ofl_shi__runwei_active", {
  card_num = 0,
  target_num = 1,
  interaction = function(self)
    return UI.OptionBox { options = self.choices, all_options = { "red", "black", "basic", "trick", "equip" }, direct_send = true }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
  visible_pile = "_expand_pile",
})

runwei:addEffect("active", {
  anim_type = "support",
  prompt = function (self, player, selected_cards, selected_targets)
    return "#ofl_shi__runwei:::"..(5 + player:getMark(runwei.name))
  end,
  audio_index = { 1, 2 },
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(runwei.name, Player.HistoryPhase) < 2
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  interaction = function(self, player)
    return UI.Spin {
      from = 1,
      to = 5 + player:getMark(runwei.name),
    }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local cards = room:getNCards(self.interaction.data)
    local event_id = room.logic.current_event_id
    room:showCards(cards, player)
    if player.dead then return end
    cards = room.logic:moveCardsHoldingAreaCheck(cards, event_id)
    if #cards == 0 then return end

    local color, type = {}, {}
    for _, id in ipairs(cards) do
      local card = Fk:getCardById(id)
      color[card:getColorString()] = color[card:getColorString()] or {}
      table.insert(color[card:getColorString()], id)
      type[card:getTypeString()] = type[card:getTypeString()] or {}
      table.insert(type[card:getTypeString()], id)
    end
    local choices = {}
    for k, _ in pairs(color) do
      if k ~= "nocolor" then
        table.insert(choices, k)
      end
    end
    for k, _ in pairs(type) do
      table.insert(choices, k)
    end
    if #choices == 0 then return end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl_shi__runwei_active",
      prompt = "#ofl_shi__runwei-choose",
      cancelable = false,
      extra_data = {
        expand_pile = cards,
        choices = choices,
      }
    })
    if not (success and dat) then
      dat = {}
      dat.targets = { player }
      dat.interaction = choices[1]
    end
    cards = {}
    if color[dat.interaction] then
      cards = color[dat.interaction]
    else
      cards = type[dat.interaction]
    end
    room:moveCardTo(cards, Card.PlayerHand, dat.targets[1], fk.ReasonJustMove, runwei.name, nil, true, dat.targets[1])
  end,
})

return runwei
