-- General: 武关羽 (tj096__wuguanyu)
-- Skill: 绝武 (tj096__juewu)
-- adapted from tenyear/pkg/tenyear_sp/skills/juewu.lua (GPL-3.0)
local tj096__juewu = fk.CreateSkill {
  name = "tj096__juewu",
}

Fk:loadTranslationTable{
  ["tj096__juewu"] = "绝武",
  [":tj096__juewu"] = "出牌阶段，你可以将一张点数为2的牌当任意伤害牌使用（每回合每种牌名限一次）。你从其他角色区域内获得牌时，你可以展示之然后其点数均视为2。",

  ["#tj096__juewu"] = "绝武：将点数为2的牌当任意伤害牌使用",
  ["#tj096__juewu-show"] = "绝武：是否展示获得的%arg张牌，令其点数视为2？",
}

tj096__juewu:addAcquireEffect(function(self, player, is_start)
  local names = {}
  for _, name in ipairs(Fk:getAllCardNames("bt")) do
    local card = Fk.all_card_types[name]
    if card.is_damage_card and not card.is_derived then
      table.insertIfNeed(names, card.name)
    end
  end
  player.room:setPlayerMark(player, tj096__juewu.name, names)
end)

tj096__juewu:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj096__juewu",
  pattern = ".",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|2",
  },
  interaction_helper = function(self, player, selected_cards)
    local all_names = player:getTableMark(tj096__juewu.name)
    local names = player:getViewAsCardNames(tj096__juewu.name, all_names, selected_cards, player:getTableMark("tj096__juewu-turn"))
    return UI.CardNameBox { choices = names, all_choices = all_names, }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or Fk.all_card_types[self.interaction.data] == nil then return nil end
    return Fk:cloneCard(self.interaction.data, nil, nil, tj096__juewu.name, cards)
  end,
  before_use = function(self, player, use)
    player.room:addTableMark(player, "tj096__juewu-turn", use.card.trueName)
  end,
  enabled_at_play = function(self, player)
    return #player:getViewAsCardNames(tj096__juewu.name, player:getTableMark(tj096__juewu.name), nil, player:getTableMark("tj096__juewu-turn")) > 0
  end,
  enabled_at_response = Util.FalseFunc,
  enabled_at_nullification = Util.FalseFunc,
})

--- cards you just obtained from other characters' areas that are still in your hand
local function getJuewuCards(player, data)
  local cards = {}
  for _, move in ipairs(data) do
    if move.to == player and move.from and move.from ~= player and move.toArea == Player.Hand then
      for _, info in ipairs(move.moveInfo) do
        local id = info.cardId
        if table.contains({Player.Hand, Player.Equip, Player.Judge}, info.fromArea) and
          table.contains(player:getCardIds("h"), id) then
          table.insert(cards, id)
        end
      end
    end
  end
  return cards
end

tj096__juewu:addEffect(fk.AfterCardsMove, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj096__juewu.name) and #getJuewuCards(player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local cards = getJuewuCards(player, data)
    if #cards > 0 and player.room:askToSkillInvoke(player, {
      skill_name = tj096__juewu.name,
      prompt = "#tj096__juewu-show:::" .. #cards,
    }) then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(event:getCostData(self).cards, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #cards == 0 then return end
    player:showCards(cards)
    if player.dead then return end
    for _, id in ipairs(cards) do
      if table.contains(player:getCardIds("h"), id) then
        room:setCardMark(Fk:getCardById(id), "tj096__juewu-inhand", 1)
      end
    end
    player:filterHandcards()
  end,
})

tj096__juewu:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player, isJudgeEvent)
    return card:getMark("tj096__juewu-inhand") > 0 and table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard(card.name, card.suit, 2)
  end,
})

-- AI：展示获得的牌令点数为2（之后能当伤害牌用），总是发动。
-- 出牌阶段：把点数为2的牌当收益最高的伤害牌用（手算牌名与目标，不走面板）
tj096__juewu:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj096__juewu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local used = player:getTableMark("tj096__juewu-turn")
    local cards = table.filter(player:getHandlyIds(), function(id)
      return Fk:getCardById(id).number == 2
    end)
    ai:sortCards(cards, "keep_value")
    local best, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      for _, name in ipairs(player:getTableMark(self.skill_name)) do
        local card = Fk:cloneCard(name, nil, nil, self.skill_name, { id })
        if not table.contains(used, card.trueName) then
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
    end
    return best, best_val
  end,
})

return tj096__juewu
