-- General: 界沮授 (tj303__jiejushou) / Skill: 渐营
-- adapted from yj/pkg/yj2014/skills/jianying.lua (trigger part) and
-- ol/pkg/ol_exyj/skills/jiaozhao.lua (view-as part) (FreeKill community packages, GPL-3.0)
local jianying = fk.CreateSkill {
  name = "tj303__jianying",
  dynamic_desc = function(self, player, lang)
    if player:getMark("tj303__jianying_upgrade") > 0 then
      return "tj303__jianying_upgrade"
    end
  end,
}

Fk:loadTranslationTable{
  ["tj303__jianying"] = "渐营",
  [":tj303__jianying"] = "当你使用牌时，若此牌与你使用的上一张牌花色或点数或牌名相同，你可以摸一张牌。每回合限一次，你可以将一张牌当任意一张不计次数基本牌使用。",
  [":tj303__jianying_upgrade"] = "当你使用牌时，若此牌与你使用的上一张牌花色或点数或牌名相同，你可以摸一张牌。每回合限X次，你可以将一张牌当任意一张不计次数即时牌使用（X为你的体力上限）。",
  ["#tj303__jianying"] = "渐营：你可以将一张牌当任意一张不计次数的基本牌使用",
  ["#tj303__jianying_upgrade"] = "渐营：你可以将一张牌当任意一张不计次数的基本牌或普通锦囊牌使用",
  ["@tj303__jianying"] = "渐营",
}

---@param player Player
local function vsLimit(player)
  if player:getMark("tj303__jianying_upgrade") > 0 then
    return player.maxHp
  end
  return 1
end

---@param player Player
local function vsEnabled(player)
  return player:usedEffectTimes(jianying.name, Player.HistoryTurn) < vsLimit(player)
end

jianying:addEffect("viewas", {
  anim_type = "special",
  pattern = ".",
  prompt = function(self, player)
    if player:getMark("tj303__jianying_upgrade") > 0 then
      return "#tj303__jianying_upgrade"
    end
    return "#tj303__jianying"
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  interaction_helper = function(self, player, selected_cards)
    local all_names = Fk:getAllCardNames(player:getMark("tj303__jianying_upgrade") > 0 and "bt" or "b")
    local names = player:getViewAsCardNames(jianying.name, all_names, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if not self.interaction.data or #cards ~= 1 then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, jianying.name, cards)
  end,
  before_use = function(self, player, use)
    use.extraUse = true
  end,
  enabled_at_play = function(self, player)
    return vsEnabled(player)
  end,
  enabled_at_response = function(self, player, response)
    return not response and vsEnabled(player)
  end,
  enabled_at_nullification = function(self, player, data)
    return player:getMark("tj303__jianying_upgrade") > 0 and vsEnabled(player) and
      (#player:getHandlyIds() > 0 or not player:isNude())
  end,
})

jianying:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jianying.name) and
      data.extra_data and data.extra_data.tj303__jianying
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jianying.name)
  end,

  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(jianying.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local suit, number, name = data.card:getSuitString(true), data.card.number, data.card.trueName
    local last = player:getTableMark("tj303__jianying_last")
    if #last == 3 and (
      (data.card.suit ~= Card.NoSuit and suit == last[1]) or
      (number > 0 and number == last[2]) or
      name == last[3]) then
      data.extra_data = data.extra_data or {}
      data.extra_data.tj303__jianying = true
    end
    room:setPlayerMark(player, "tj303__jianying_last", { suit, number, name })
    room:setPlayerMark(player, "@tj303__jianying", { suit, number })
  end,
})

jianying:addLoseEffect(function(self, player)
  local room = player.room
  room:setPlayerMark(player, "@tj303__jianying", 0)
  room:setPlayerMark(player, "tj303__jianying_last", 0)
end)

-- AI：摸牌纯收益。转化只在出牌阶段考虑：用最不值钱的一张牌，从几种常用牌名里挑推演收益最高的一种/目标
local JIANYING_NAMES = { "peach", "ex_nihilo", "snatch", "dismantlement", "duel", "slash", "fire_slash", "thunder_slash" }
jianying:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})
jianying:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 3,
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    local cost = ai:getCardValue(id, "keep_value") / 10
    local all = Fk:getAllCardNames(player:getMark("tj303__jianying_upgrade") > 0 and "bt" or "b")
    local best, best_val = nil, 0
    for _, name in ipairs(JIANYING_NAMES) do
      if table.contains(all, name) then
        local card = Fk:cloneCard(name, nil, nil, self.skill_name, { id })
        if player:canUse(card) then
          if card.skill:getMinTargetNum(player) == 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = { player }, card = card }
            end) - cost
            if v > best_val then best, best_val = { { id }, {}, name }, v end
          else
            for _, p in ipairs(ai.room.alive_players) do
              if p ~= player and player:canUseTo(card, p) then
                local v = ai:getBenefitOfEvents(function(logic)
                  logic:useCard { from = player, tos = { p }, card = card }
                end) - cost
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

return jianying
