-- General: tj227__cenhun (岑昏)  Skill: 兴功 的转化部分（附带技能，attached skill）
-- 原创；交互写法参考 tenyear/pkg/tenyear_huicui/skills/jiusi.lua (FreeKill community package, GPL-3.0)

local viewas = fk.CreateSkill {
  name = "tj227__xinggong_viewas&",
}

Fk:loadTranslationTable{
  ["tj227__xinggong_viewas&"] = "兴功",
  [":tj227__xinggong_viewas&"] = "直到你的下个回合开始，你可以将一张牌名带有食物的牌当一张牌名带有食物的非装备牌使用。",

  ["#tj227__xinggong_viewas&"] = "兴功：你可以将一张食物牌当另一种食物牌使用",
}

local FOOD_CHARS = { "桃", "酒", "谷", "粮", "宴", "梅", "肉", "果", "饼", "饭", "米", "茶",
  "羊", "牛", "马", "兔", "猪", "鸡", "鸭", "鹅", "鱼" }
local function isFoodName(name)
  local zh = Fk:translate(name, "zh_CN")
  for _, ch in ipairs(FOOD_CHARS) do
    if zh:find(ch, 1, true) then return true end
  end
  return false
end

--- 所有食物（非装备）牌名
local function foodNames()
  return table.filter(Fk:getAllCardNames("btd"), function(name)
    return isFoodName(name)
  end)
end

viewas:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic,trick",
  prompt = "#tj227__xinggong_viewas&",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and isFoodName(Fk:getCardById(to_select).trueName)
  end,
  interaction_helper = function(self, player, selected_cards)
    local all_names = foodNames()
    local names = player:getViewAsCardNames(viewas.name, all_names, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, viewas.name, cards)
  end,
  enabled_at_play = function(self, player)
    return not player:isNude()
  end,
  enabled_at_response = function(self, player, response)
    return not response and not player:isNude()
  end,
})

-- AI（只在出牌阶段）：把不是【桃】的食物手牌转成【桃】（受伤时）或【兵粮寸断】（对敌人），
--     收益要高过原牌的保留价值。被要求出桃/酒时引擎只看真牌，这里不管。
viewas:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local names = table.filter({ "peach", "supply_shortage" }, function(n)
      return table.contains(foodNames(), n)
    end)
    local best, best_val = nil, 0
    for _, id in ipairs(player:getCardIds("h")) do
      local src = Fk:getCardById(id)
      if isFoodName(src.trueName) and src.trueName ~= "peach" then
        local cost = ai:getCardValue(id, "keep_value") * 20
        for _, name in ipairs(names) do
          if name ~= src.trueName then
            local card = Fk:cloneCard(name)
            card:addSubcard(id)
            card.skillName = viewas.name
            if name == "peach" then
              if player:isWounded() and player:canUse(card) then
                local v = ai:getBenefitOfEvents(function(logic)
                  logic:useCard { from = player, tos = { player }, card = card }
                end) - cost
                if v > best_val then best, best_val = { { id }, {}, name }, v end
              end
            else
              for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
                if ai:isEnemy(p) and player:canUseTo(card, p) then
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
    end
    return best, best_val
  end,
})

return viewas
