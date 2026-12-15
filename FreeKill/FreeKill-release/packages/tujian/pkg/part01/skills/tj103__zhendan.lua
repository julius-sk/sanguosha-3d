-- General: tj103__hezhaoyun (合赵云)  Skill: tj103__zhendan (镇胆)
-- adapted from ol/pkg/jsrg/skills/zhendan.lua (GPL-3.0)
local zhendan = fk.CreateSkill {
  name = "tj103__zhendan",
}

Fk:loadTranslationTable{
  ["tj103__zhendan"] = "镇胆",
  [":tj103__zhendan"] = "你可以将一张非基本手牌当任意基本牌使用或打出；当你受到伤害后或每轮结束时，你摸X张牌，此技能本轮失效（X为本轮所有角色执行过的回合数且至多为5）。",

  ["#tj103__zhendan"] = "镇胆：你可以将一张非基本牌当基本牌使用或打出",

}

zhendan:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#tj103__zhendan",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|^equip|.|trick,equip",
  },
  interaction_helper = function(self, player, selected_cards)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(zhendan.name, all_names, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, zhendan.name, cards)
  end,
  enabled_at_play = function (self, player)
    return #player:getViewAsCardNames(zhendan.name, Fk:getAllCardNames("b"), nil) > 0
  end,
  -- games 2026-12-13: while the engine sets up a response request (AI side), getViewAsCardNames can hit
  -- Player:canUseOrResponseInCurrent with no request handler yet (player.lua "index nil 'handler'").
  -- Guard it; if the check cannot run, leave the button enabled (the name box still filters the names).
  enabled_at_response = function (self, player, response)
    local ok, names = pcall(player.getViewAsCardNames, player, zhendan.name, Fk:getAllCardNames("b"), nil)
    return not ok or #names > 0
  end,
})

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    local currentTurn = room.logic:getCurrentEvent():findParent(GameEvent.Turn)

    local num = #room.logic:getEventsOfScope(GameEvent.Turn, 5, function(e)
      return not (currentTurn and currentTurn.id == e.id)
    end, Player.HistoryRound)
    player:drawCards(math.min(num, 5), zhendan.name)
    room:invalidateSkill(player, zhendan.name, "-round")
  end,
}

zhendan:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhendan.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

zhendan:addEffect(fk.RoundEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhendan.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

-- AI. Play phase: turn the cheapest non-basic hand card into a peach (when hurt) or a slash at an enemy,
-- only when no real copy of that card is in hand. Requests (a jink to use, a jink / slash to play out):
-- answer with the cheapest non-basic hand card; anything else is declined (false).
zhendan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local cards = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).type ~= Card.TypeBasic and Fk:getCardById(id).trueName ~= "nullification"
    end)
    if #cards == 0 then return ai.command ~= "PlayCard" and false or nil end
    ai:sortCards(cards, "keep_value")
    local id = cards[1]
    if ai.command ~= "PlayCard" then
      local pattern = ai.data[2]
      if (ai.command ~= "AskForUseCard" and ai.command ~= "AskForResponseCard") or type(pattern) ~= "string" then
        return false
      end
      -- a slash that must be *used* needs a target, a peach may be asked for an enemy: real cards only
      local names = ai.command == "AskForResponseCard" and { "jink", "slash" } or { "jink" }
      for _, name in ipairs(names) do
        if Exppattern:Parse(pattern):match(Fk:cloneCard(name)) then return { { id }, {}, name }, 1 end
      end
      return false
    end
    local best, best_v = nil, 0
    for _, name in ipairs({ "peach", "slash" }) do
      local real = table.find(player:getCardIds("h"), function(c) return Fk:getCardById(c).trueName == name end)
      local card = Fk:cloneCard(name, nil, nil, zhendan.name, { id })
      if not real and player:canUse(card) then
        local cands = card.skill:getMinTargetNum(player) == 0 and { {} } or
          table.map(card:getAvailableTargets(player, {}), function(p) return { p } end)
        for _, t in ipairs(cands) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = player, tos = #t > 0 and t or { player }, card = card }
          end) - ai:getCardValue(id, "keep_value") / 5
          if v > best_v then best, best_v = { { id }, t, name }, v end
        end
      end
    end
    return best, best_v
  end,
})

return zhendan
