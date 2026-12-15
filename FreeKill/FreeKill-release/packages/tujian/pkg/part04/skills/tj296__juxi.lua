-- General: 威公孙瓒 (tj296__weigongsunzan)
-- Skill: 举袭 (tj296__juxi)
-- adapted from tenyear/pkg/tenyear_wei/skills/juxi.lua

local juxi = fk.CreateSkill{
  name = "tj296__juxi",
}

Fk:loadTranslationTable{
  ["tj296__juxi"] = "举袭",
  [":tj296__juxi"] = "出牌阶段限一次，若你手牌中没有可以使用的伤害牌，你可以视为使用本回合未以此法使用过的伤害牌。若如此做，本回合此牌名的牌置入弃牌堆后，此技能视为未发动过。",

  ["#tj296__juxi"] = "举袭：视为使用一张本回合未以此法使用过的伤害牌",
}

juxi:addAcquireEffect(function(self, player, is_start)
  local names = {}
  for _, name in ipairs(Fk:getAllCardNames("bt")) do
    local card = Fk.all_card_types[name]
    if card.is_damage_card then
      table.insertIfNeed(names, card.name)
    end
  end
  player.room:setPlayerMark(player, juxi.name, names)
end)

juxi:addLoseEffect(function(self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, juxi.name, 0)
  room:setPlayerMark(player, "tj296__juxi-turn", 0)
  room:setPlayerMark(player, "tj296__juxi_reset-turn", 0)
end)

juxi:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj296__juxi",
  pattern = ".",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {},
  },
  interaction_helper = function(self, player)
    local all_names = player:getTableMark(juxi.name)
    local names = player:getViewAsCardNames(juxi.name, all_names, {}, player:getTableMark("tj296__juxi-turn"))
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if Fk.all_card_types[self.interaction.data] == nil then return nil end
    return Fk:cloneCard(self.interaction.data, nil, nil, juxi.name)
  end,
  before_use = function(self, player, use)
    local room = player.room
    local name = use.card.trueName
    room:addTableMark(player, "tj296__juxi-turn", use.card.name)
    room:addTableMarkIfNeed(player, "tj296__juxi_reset-turn", name)
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(juxi.name, Player.HistoryPhase) < 1 and
      table.every(player:getCardIds("h"), function(id)
        local card = Fk:getCardById(id)
        return not card.is_damage_card or #card:getAvailableTargets(player) == 0
      end)
  end,
  enabled_at_response = Util.FalseFunc,
})

juxi:addEffect(fk.AfterCardsMove, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(juxi.name, true) and player:usedSkillTimes(juxi.name, Player.HistoryPhase) > 0 then
      local names = player:getTableMark("tj296__juxi_reset-turn")
      if #names > 0 then
        for _, move in ipairs(data) do
          if move.toArea == Card.DiscardPile then
            for _, info in ipairs(move.moveInfo) do
              if table.contains(names, Fk:getCardById(info.cardId, true).trueName) then
                return true
              end
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:setSkillUseHistory(juxi.name, 0, Player.HistoryPhase)
  end,
})

-- AI：出牌阶段在可选的伤害牌名里挑收益最高的用法（手算目标，不走面板）
juxi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local used = player:getTableMark("tj296__juxi-turn")
    local best, best_val = nil, 0
    for _, name in ipairs(player:getTableMark(juxi.name)) do
      if not table.contains(used, name) then
        local card = Fk:cloneCard(name, nil, nil, juxi.name)
        if player:canUse(card) and not player:prohibitUse(card) then
          local n = card.skill:getMinTargetNum(player)
          if n == 0 then
            local tos = card:getDefaultTarget(player)
            if #tos > 0 then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = player, tos = tos, card = card }
              end)
              if v > best_val then best, best_val = { {}, {}, name }, v end
            end
          elseif n == 1 then
            for _, p in ipairs(ai.room.alive_players) do
              if ai:isEnemy(p) and player:canUseTo(card, p) then
                local v = ai:getBenefitOfEvents(function(logic)
                  logic:useCard { from = player, tos = { p }, card = card }
                end)
                if v > best_val then best, best_val = { {}, { p }, name }, v end
              end
            end
          end
        end
      end
    end
    return best, best_val
  end,
})

return juxi
