-- General: 蔡邕 (tj319__caiyong) / Skill: 飞白 (tj319__feibai)
-- 图鉴原创（官方两版「飞白」都与“书”无关）
local feibai = fk.CreateSkill {
  name = "tj319__feibai",
}

Fk:loadTranslationTable{
  ["tj319__feibai"] = "飞白",
  [":tj319__feibai"] = "你可以从“书”中和场上的牌中移去字数和或字数差为X的牌（必须包含“书”），视为使用或打出一张字数为X的即时牌。如果这些移去的牌花色相同或均为你的“书”，你摸X张牌。",

  ["#tj319__feibai"] = "飞白：移去“书”和场上的牌（须含“书”），视为使用或打出一张字数等于这些牌字数之和（两张牌时也可为字数之差）的即时牌",
}

local BOOK = "$tj319__book"

local function len(id)
  return Fk:getCardById(id):getNameLength(true)
end

--- 选中的牌能凑出的字数：字数和；恰好两张牌时还有字数差
local function sizes(cards)
  local sum = 0
  for _, id in ipairs(cards) do sum = sum + len(id) end
  local ret = { sum }
  if #cards == 2 then
    local d = math.abs(len(cards[1]) - len(cards[2]))
    if d > 0 then table.insert(ret, d) end
  end
  return ret
end

feibai:addEffect("viewas", {
  anim_type = "special",
  pattern = ".|.|.|.|.|basic,trick",
  prompt = "#tj319__feibai",
  expand_pile = function(self, player)
    local ids = table.simpleClone(player:getPile(BOOK))
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      table.insertTable(ids, p:getCardIds("ej"))
    end
    return ids
  end,
  card_filter = function(self, player, to_select, selected)
    if table.contains(player:getPile(BOOK), to_select) then return true end
    local owner = Fk:currentRoom():getCardOwner(to_select)
    local area = Fk:currentRoom():getCardArea(to_select)
    return owner ~= nil and (area == Card.PlayerEquip or area == Card.PlayerJudge)
  end,
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("bt")
    local names = player:getViewAsCardNames(feibai.name, all_names)
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  view_as = function(self, player, cards)
    if #cards == 0 or not self.interaction.data then return end
    if not table.find(cards, function(id) return table.contains(player:getPile(BOOK), id) end) then return end
    local card = Fk:cloneCard(self.interaction.data)
    if not table.contains(sizes(cards), card:getNameLength(true)) then return end
    card.skillName = feibai.name
    card:addFakeSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    local cards = table.simpleClone(use.card.fake_subcards)
    local all_book = table.every(cards, function(id) return table.contains(player:getPile(BOOK), id) end)
    local suit = Fk:getCardById(cards[1]).suit
    local same_suit = suit ~= Card.NoSuit and table.every(cards, function(id) return Fk:getCardById(id).suit == suit end)
    room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, feibai.name, nil, true, player)
    if (all_book or same_suit) and not player.dead then
      player:drawCards(use.card:getNameLength(true), feibai.name)
    end
  end,
  enabled_at_play = function(self, player)
    return #player:getPile(BOOK) > 0
  end,
  enabled_at_response = function(self, player, response)
    return #player:getPile(BOOK) > 0
  end,
  enabled_at_nullification = function(self, player)
    return #player:getPile(BOOK) > 0
  end,
})

-- AI：出牌阶段只用“书”（一张或两张，字数和/差）转化，这样必摸 X 张；按牌名×目标估值，收益为正才用。
-- 响应交给引擎默认方案。
feibai:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local p = ai.player
    local books = p:getPile("$tj319__book")
    if #books == 0 then return nil end
    local spec = Fk.skills[self.skill_name]:interaction(p)
    if not (spec and spec.choices) then return nil end
    local function len(id) return Fk:getCardById(id):getNameLength(true) end
    local combos = {}
    for i, a in ipairs(books) do
      combos[len(a)] = combos[len(a)] or { a }
      for j = i + 1, #books do
        local b = books[j]
        combos[len(a) + len(b)] = combos[len(a) + len(b)] or { a, b }
        local d = math.abs(len(a) - len(b))
        if d > 0 then combos[d] = combos[d] or { a, b } end
      end
    end
    local best, best_v = nil, 0
    for _, name in ipairs(spec.choices) do
      local n = Fk:cloneCard(name):getNameLength(true)
      local sub = combos[n]
      if sub and name ~= "jink" and name ~= "nullification" and name ~= "collateral" then
        ai.handler:update("Interaction", "1", "update", name)
        for _, id in ipairs(sub) do ai:selectCard(id, true) end
        local card = ai:getSelectedCard()
        if card then
          local cands = card.skill:getMinTargetNum(p) == 0 and { {} } or {}
          for _, t in ipairs(ai:getEnabledTargets()) do table.insert(cands, { t }) end
          for _, t in ipairs(cands) do
            local ok, v = pcall(ai.getBenefitOfEvents, ai, function(logic)
              logic:useCard { from = p, tos = #t > 0 and t or { p }, card = card }
            end)
            if ok and v > 0 then
              v = v + 40 * n - 20 * #sub
              if v > best_v then best, best_v = { table.simpleClone(sub), t, name }, v end
            end
          end
        end
        ai:unSelectAllTargets()
        for _, id in ipairs(sub) do ai:selectCard(id, false) end
      end
    end
    return best, best_v
  end,
})

return feibai
