-- General: 徐妏 (tj087__xuwen) / Skill: 赋绘 (tj087__fuhui)
-- adapted from tenyear/pkg/tenyear_huicui/skills/fuhui.lua (FreeKill community package, GPL-3.0)
local tj087__fuhui = fk.CreateSkill{
  name = "tj087__fuhui",
}

Fk:loadTranslationTable{
  ["tj087__fuhui"] = "赋绘",
  [":tj087__fuhui"] = "每回合每种牌名限一次，你可以将两张手牌当一张基本牌或普通锦囊牌使用，若这两张牌的花色组合为本回合首次，你可以摸一张牌。",

  ["#tj087__fuhui"] = "赋绘：转化两张手牌",

}

-- 神人AI哥，那我要从组合中反推怎么办啊
-- 直接杀了改新逻辑

-- 响应时机可用的牌名。不直接用 getViewAsCardNames：服务器端询问【无懈可击】时没有当前请求（current_request_handler 为空），它会报错（games 2026-12-13）
local function respNames(player, skill_name, all_names, ban)
  if ClientInstance and ClientInstance.current_request_handler then
    return player:getViewAsCardNames(skill_name, all_names, nil, ban)
  end
  if Fk.currentResponsePattern == nil then return {} end
  local exp = Exppattern:Parse(Fk.currentResponsePattern)
  return table.filter(all_names, function(name)
    if ban and table.contains(ban, name) then return false end
    local c = Fk:cloneCard(name)
    c.skillName = skill_name
    return exp:match(c) and not player:prohibitUse(c)
  end)
end

local function getCombinationID(a, b)
  if a > b then
    a, b = b, a
  end
  return a * 10 + b
end

local function getCombineStrFromId(id)
  local suit1 = id // 10
  local suit2 = id % 10
  ---@diagnostic disable-next-line
  return Fk:translate(Card.getSuitString({suit=suit1},true)) ..
  ---@diagnostic disable-next-line
    Fk:translate(Card.getSuitString({suit=suit2},true))
end


tj087__fuhui:addEffect("viewas", {
  prompt = function(self, player, selected_cards)
    local ret = Fk:translate("#tj087__fuhui")
    local used = ""
    local existingCombines = player:getTableMark("tj087__fuhui_suits-turn")
    if #existingCombines > 0 then
      local strs = table.map(existingCombines, getCombineStrFromId)
      used = "(已用过：" .. table.concat(strs, "/") .. ")"
    end

    ret = ret .. " " .. used

    if #selected_cards == 2 then
      local id = getCombinationID(Fk:getCardById(selected_cards[1]).suit, Fk:getCardById(selected_cards[2]).suit)
      if not table.contains(existingCombines, id) then
        ret = '<b>此组合为本回合首次！</b><br>' .. ret
      end
    end
    return ret
  end,
  pattern = ".",
  handly_pile = true,
  filter_pattern = {
    max_num = 2,
    min_num = 2,
    pattern = ".|.|.|^equip",
  },
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    local all_names = Fk:getAllCardNames("bt")
    return UI.CardNameBox {
      choices = player:getViewAsCardNames(tj087__fuhui.name, all_names, selected_cards, player:getTableMark("tj087__fuhui-turn")),
      all_choices = all_names
    }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 2 or not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, tj087__fuhui.name, cards)
  end,
  before_use = function(self, player, use)
    local room = player.room
    room:addTableMark(player, "tj087__fuhui-turn", use.card.trueName)

    local existingCombines = player:getTableMark("tj087__fuhui_suits-turn")
    local a = Fk:getCardById(use.card.subcards[1]).suit
    local b = Fk:getCardById(use.card.subcards[2]).suit
    local id = getCombinationID(a, b)
    if not table.contains(existingCombines, id) then
      table.insert(existingCombines, id)
      room:setPlayerMark(player, "tj087__fuhui_suits-turn", existingCombines)
      use.extra_data = use.extra_data or {}
      use.extra_data.tj087__fuhui_draw = true
    end
  end,
  after_use = function (self, player, use)
    if use.extra_data and use.extra_data.tj087__fuhui_draw and not player.dead then
      player:drawCards(1, tj087__fuhui.name)
    end
  end,
  enabled_at_response = function(self, player, response)
    return not response and
      #respNames(player, tj087__fuhui.name, Fk:getAllCardNames("bt"), player:getTableMark("tj087__fuhui-turn")) > 0
  end,
  enabled_at_nullification = function (self, player, data)
    -- Asked outside a normal use/response request, so do not go through
    -- getViewAsCardNames here (it needs the current request handler).
    return #player:getHandlyIds() > 1 and
      not table.contains(player:getTableMark("tj087__fuhui-turn"), "nullification")
  end
})

-- AI (play phase only; responses use the engine default): turn the two cheapest non-equip hand cards into
-- the most profitable of a few basic/trick cards; a new suit pair (draws 1) makes it cheaper.
tj087__fuhui:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local hand = table.filter(player:getHandlyIds(), function(id) return Fk:getCardById(id).type ~= Card.TypeEquip end)
    if #hand < 2 then return nil end
    ai:sortCards(hand, "keep_value")
    local sub = { hand[1], hand[2] }
    local used = player:getTableMark("tj087__fuhui-turn")
    local pair = getCombinationID(Fk:getCardById(sub[1]).suit, Fk:getCardById(sub[2]).suit)
    local cost = table.contains(player:getTableMark("tj087__fuhui_suits-turn"), pair) and 90 or 50
    local best, best_v = nil, 0
    for _, name in ipairs({ "peach", "ex_nihilo", "snatch", "dismantlement", "duel", "slash" }) do
      if not table.contains(used, name) then
        local card = Fk:cloneCard(name)
        card:addSubcards(sub)
        card.skillName = self.skill_name
        if player:canUse(card) and not player:prohibitUse(card) then
          local cands = card.skill:getMinTargetNum(player) == 0 and { {} } or
            table.map(card:getAvailableTargets(player, {}), function(p) return { p } end)
          for _, t in ipairs(cands) do
            local ok, v = pcall(ai.getBenefitOfEvents, ai, function(logic)
              logic:useCard { from = player, tos = #t > 0 and t or { player }, card = card }
            end)
            v = (ok and v or 0) - cost
            if v > best_v then best, best_v = { sub, t, name }, v end
          end
        end
      end
    end
    return best, best_v
  end,
})

return tj087__fuhui
