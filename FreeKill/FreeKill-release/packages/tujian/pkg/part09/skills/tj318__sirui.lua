-- General: 乐祢衡 (tj318__lemiheng) / Skill: 思锐
-- adapted from tenyear/pkg/tenyear_huicui/skills/sirui.lua
local sirui = fk.CreateSkill {
  name = "tj318__sirui",
}

Fk:loadTranslationTable{
  ["tj318__sirui"] = "思锐",
  [":tj318__sirui"] = "出牌阶段限一次，你可以将一张牌当与此牌牌名字数相等的基本牌或普通锦囊牌使用（无距离和次数限制）。",

  ["#tj318__sirui"] = "思锐：将一张牌当牌名字数相等的牌使用（无距离和次数限制）",

}

sirui:addEffect("viewas", {
  prompt = "#tj318__sirui",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  interaction_helper = function(self, player, selected_cards)
    if #selected_cards == 0 then return end
    local n = Fk:getCardById(selected_cards[1]):getNameLength()
    local all_names = table.filter(Fk:getAllCardNames("bt"), function(name)
      return Fk:cloneCard(name):getNameLength() == n
    end)
    local names = player:getViewAsCardNames(sirui.name, all_names, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if #cards == 0 or not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, sirui.name, cards)
  end,
  before_use = function(self, player, use)
    use.extraUse = true
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(sirui.name, Player.HistoryPhase) == 0
  end,
})

sirui:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and table.contains(card.skillNames, sirui.name)
  end,
  bypass_distances = function(self, player, skill, card)
    return card and table.contains(card.skillNames, sirui.name)
  end,
})

-- AI（出牌阶段）: 每张手牌试同字数的好牌名（无中生有、顺手牵羊、过河拆桥、决斗、杀、火攻、桃），
-- 用模拟收益挑最好的一组；响应时交给引擎默认方案
local sirui_names = { "ex_nihilo", "snatch", "dismantlement", "duel", "fire__slash", "thunder__slash", "slash", "fire_attack", "peach" }
sirui:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 3,
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local hand = player:getCardIds("h")
    ai:sortCards(hand, "keep_value")
    local best, best_val = nil, 30
    for i = 1, math.min(4, #hand) do
      local id = hand[i]
      local n = Fk:getCardById(id):getNameLength()
      for _, name in ipairs(sirui_names) do
        local card = Fk.all_card_types[name] and Fk:cloneCard(name, nil, nil, sirui.name, { id })
        if card and card:getNameLength() == n and player:canUse(card) and not player:prohibitUse(card) then
          if name == "ex_nihilo" or name == "peach" then
            if name ~= "peach" or player:isWounded() then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = player, tos = { player }, card = card }
              end)
              if v > best_val then best, best_val = { { id }, {}, name }, v end
            end
          else
            for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
              if ai:isEnemy(p) and player:canUseTo(card, p) then
                local v = ai:getBenefitOfEvents(function(logic)
                  logic:useCard { from = player, tos = { p }, card = card }
                end)
                if v > best_val then best, best_val = { { id }, { p }, name }, v end
              end
            end
          end
        end
      end
    end
    return best, best_val
  end,
})

return sirui
