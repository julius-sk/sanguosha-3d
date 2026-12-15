-- General: 威曹丕 (tj016__weicaopi)
-- Skill: 肃纲 (tj016__sugang)
-- adapted from tenyear/pkg/tenyear_wei/skills/sugang.lua (GPL-3.0)
local tj016__sugang = fk.CreateSkill {
  name = "tj016__sugang",
  related_skills = { "tj016__xingshang" },
}

Fk:loadTranslationTable{
  ["tj016__sugang"] = "肃纲",
  [":tj016__sugang"] = "出牌阶段开始时，你可以进行判定并获得判定牌，然后选择至多两项：1.本回合可以将此牌当任意伤害牌使用且本轮获得“行殇”；2.展示一张手牌，然后本回合所有角色均只能使用点数在判定牌与展示牌之间的手牌；3.“典论”中的“等量”改为“两倍数量”直到回合结束。",

  ["#tj016__sugang"] = "肃纲：你可以将“肃纲”牌当任意伤害牌使用",
  ["tj016__sugang1"] = "本回合可以将%arg当任意伤害牌使用且本轮获得“行殇”",
  ["tj016__sugang2"] = "展示一张手牌，本回合所有角色只能使用点数介于%arg和展示牌之间的手牌",
  ["tj016__sugang3"] = "本回合“典论”中的“等量”改为“两倍数量”",
  ["#tj016__sugang-choice"] = "肃纲：选择至多两项",
  ["@@tj016__sugang-inhand-turn"] = "肃纲",
  ["#tj016__sugang-show"] = "肃纲：请展示一张手牌，本回合所有角色只能使用点数介于%arg和展示牌之间的手牌",
  ["@tj016__sugang-turn"] = "肃纲",
}

tj016__sugang:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj016__sugang",
  pattern = ".",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select):getMark("@@tj016__sugang-inhand-turn") > 0
  end,
  interaction_helper = function(self, player, selected_cards)
    local all_names = player:getTableMark(tj016__sugang.name)
    local names = player:getViewAsCardNames(tj016__sugang.name, all_names, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or Fk.all_card_types[self.interaction.data] == nil then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, tj016__sugang.name, cards)
  end,
  enabled_at_play = function(self, player)
    return table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark("@@tj016__sugang-inhand-turn") > 0
    end)
  end,
  -- games 2026-12-13: while the engine sets up a response request (AI side), getViewAsCardNames can hit
  -- Player:canUseOrResponseInCurrent with no request handler yet (player.lua "index nil 'handler'").
  -- Guard it; if the check cannot run, leave the button enabled (the name box still filters the names).
  enabled_at_response = function(self, player, response)
    if response then return end
    local cards = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark("@@tj016__sugang-inhand-turn") > 0
    end)
    return #cards > 0 and
      table.find(cards, function(id)
        local ok, names = pcall(player.getViewAsCardNames, player, tj016__sugang.name,
          player:getTableMark(tj016__sugang.name), {id})
        return not ok or #names > 0
      end)
  end,
  enabled_at_nullification = Util.FalseFunc,
})

tj016__sugang:addAcquireEffect(function(self, player, is_start)
  local room = player.room
  local names = {}
  for _, name in ipairs(Fk:getAllCardNames("bt")) do
    if Fk:cloneCard(name).is_damage_card then
      table.insert(names, name)
    end
  end
  room:setPlayerMark(player, tj016__sugang.name, names)
end)

tj016__sugang:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj016__sugang.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = tj016__sugang.name,
      pattern = ".",
    }
    room:judge(judge)
    if player.dead then return end
    local card = judge.card and Fk:getCardById(judge.card.id, true) or nil
    local all_choices, choices = {}, {}
    if card then
      table.insert(all_choices, "tj016__sugang1:::"..card:toLogString())
      table.insert(all_choices, "tj016__sugang2:::"..judge.card.number)
      if table.contains(player:getCardIds("h"), card.id) then
        table.insert(choices, "tj016__sugang1:::"..card:toLogString())
      end
    end
    if not player:isKongcheng() then
      table.insert(choices, "tj016__sugang2:::"..judge.card.number)
    end
    table.insert(all_choices, "tj016__sugang3")
    table.insert(choices, "tj016__sugang3")
    local choice = room:askToChoices(player, {
      choices = choices,
      min_num = 1,
      max_num = 2,
      skill_name = tj016__sugang.name,
      prompt = "#tj016__sugang-choice",
      cancelable = true,
    })
    if #choice == 0 then return end
    if table.find(choice, function(c)
      return c:startsWith("tj016__sugang1")
    end) then
      room:setCardMark(card, "@@tj016__sugang-inhand-turn", 1)
      if not player:hasSkill("tj016__xingshang", true) then
        room:handleAddLoseSkills(player, "tj016__xingshang")
        local round_event = room.logic:getCurrentEvent():findParent(GameEvent.Round)
        if round_event then
          round_event:addCleaner(function()
            room:handleAddLoseSkills(player, "-tj016__xingshang")
          end)
        end
      end
    end
    if table.find(choice, function(c)
      return c:startsWith("tj016__sugang2")
    end) then
      local id = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = tj016__sugang.name,
        prompt = "#tj016__sugang-show:::"..judge.card.number,
        cancelable = false,
      })[1] or player:getCardIds("h")[1]
      local number1, number2 = judge.card.number, Fk:getCardById(id).number
      if number1 > number2 then
        number1, number2 = number2, number1
      end
      player:showCards(id)
      if not player.dead then
        if player:getMark("tj016__sugang-turn") ~= 0 then
          number1 = math.min(number1, player:getMark("tj016__sugang-turn")[1])
          number2 = math.max(number2, player:getMark("tj016__sugang-turn")[2])
        end
        room:setPlayerMark(player, "tj016__sugang-turn", {number1, number2})
        room:setPlayerMark(player, "@tj016__sugang-turn", number1..", "..number2)
      end
    end
    if table.contains(choice, "tj016__sugang3") then
      room:setPlayerMark(player, "tj016__dianlun_update-turn", 1)
    end
  end,
})

tj016__sugang:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.reason == tj016__sugang.name and player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, nil, player, tj016__sugang.name)
  end,
})

tj016__sugang:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if card then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      if #subcards > 0 and table.every(subcards, function(id)
        return table.contains(player:getCardIds("h"), id)
      end) then
        for _, p in ipairs(Fk:currentRoom().alive_players) do
          local mark = p:getTableMark("tj016__sugang-turn")
          if #mark == 2 then
            local num_pattern = ".|0," .. mark[1]
            if mark[1] ~= mark[2] then
              num_pattern = num_pattern .. "~" .. mark[2]
            end
            if not card:matchVSPattern(num_pattern) then
              for _, id in ipairs(subcards) do
                local c = Fk:getCardById(id)
                if c:getMark("@@tj016__dianlun-inhand-turn") == 0 then
                  return true
                end
              end
            end
          end
        end
      end
    end
  end,
})

-- AI：判定拿牌免费，总是发动；选项 1（判定牌当任意伤害牌、获得行殇）+ 3（典论翻倍），不选会限制自己的选项 2
tj016__sugang:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj016__sugang:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local ret = {}
    for _, c in ipairs(ai.data[1]) do
      if c:startsWith("tj016__sugang1") or c == "tj016__sugang3" then table.insert(ret, c) end
    end
    if #ret == 0 then return { ai.data[1][1] }, 0 end
    return ret, 1
  end,
})
-- 出牌阶段：把“肃纲”牌当收益最高的伤害牌用（手算牌名与目标，不走面板）；响应时交给引擎默认方案
tj016__sugang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then -- 如展示牌（askToCards）
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local cards = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark("@@tj016__sugang-inhand-turn") > 0
    end)
    local best, best_val = nil, 0
    for _, id in ipairs(cards) do
      for _, name in ipairs(player:getTableMark(self.skill_name)) do
        local card = Fk:cloneCard(name, nil, nil, self.skill_name, { id })
        local options = {}
        local n = card:getSkill(player):getMinTargetNum(player)
        if n == 0 then
          options = { {} }
        elseif n == 1 then
          for _, p in ipairs(card:getAvailableTargets(player)) do table.insert(options, { p }) end
        end
        for _, tos in ipairs(options) do
          local sim = #tos > 0 and tos or card:getDefaultTarget(player)
          if #sim > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = sim, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
            if v > best_val then best, best_val = { { id }, tos, name }, v end
          end
        end
      end
    end
    return best, best_val
  end,
})

return tj016__sugang
