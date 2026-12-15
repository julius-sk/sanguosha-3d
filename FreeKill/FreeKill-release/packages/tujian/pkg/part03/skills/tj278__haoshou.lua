-- General: tj278__weidongzhuo (威董卓)  Skill: 豪首
-- original（与十周年星董卓的同名主公技无关；转化技写法参考 tenyear/pkg/tenyear_huicui/skills/gengdu.lua）

local haoshou = fk.CreateSkill {
  name = "tj278__haoshou",
}

Fk:loadTranslationTable{
  ["tj278__haoshou"] = "豪首",
  [":tj278__haoshou"] = "每回合各限一次，①你可以将一张黑色牌当【酒】使用；②你可以将一张四字牌当【推心置腹】使用。",

  ["#tj278__haoshou"] = "豪首：将一张黑色牌当【酒】使用，或将一张牌名为四个字的牌当【推心置腹】使用（每回合各限一次）",
}

local all_names = { "analeptic", "sincere_treat" }

---@param player Player
local function unusedNames(player)
  return table.filter(all_names, function(name)
    return not table.contains(player:getTableMark("tj278__haoshou-turn"), name)
  end)
end

haoshou:addEffect("viewas", {
  anim_type = "special",
  pattern = "analeptic,sincere_treat",
  prompt = "#tj278__haoshou",
  handly_pile = true,
  interaction = function(self, player)
    local names = player:getViewAsCardNames(haoshou.name, unusedNames(player))
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = function(self, player, to_select, selected)
    if #selected ~= 0 or not self.interaction.data then return false end
    local card = Fk:getCardById(to_select)
    if self.interaction.data == "analeptic" then
      return card.color == Card.Black
    else
      -- 四字牌：牌名（中文）恰为四个字
      return card:getNameLength() == 4
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not table.contains(all_names, self.interaction.data) then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = haoshou.name
    card:addSubcard(cards[1])
    return card
  end,
  before_use = function(self, player, use)
    player.room:addTableMarkIfNeed(player, "tj278__haoshou-turn", use.card.trueName)
  end,
  enabled_at_play = function(self, player)
    return #unusedNames(player) > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and #unusedNames(player) > 0
  end,
  enabled_at_nullification = Util.FalseFunc,
})

-- 出牌阶段：手里有可用的【杀】时把最便宜的黑牌当【酒】（犷勇：指定自己还 +1 体力上限）；
-- 体力上限 >= 5 时把四字牌当【推心置腹】给收益最高的目标（犷勇会 -1 上限，所以上限低时不用）。
-- 响应（濒死用酒）交给引擎默认方案。
haoshou:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local used = player:getTableMark("tj278__haoshou-turn")
    local hand = player:getCardIds("h")
    local best, best_val = nil, 0
    if not table.contains(used, "analeptic") then
      local slash = table.find(hand, function(id)
        local c = Fk:getCardById(id)
        return c.trueName == "slash" and player:canUse(c)
      end)
      if slash then
        local blacks = table.filter(hand, function(id)
          return id ~= slash and Fk:getCardById(id).color == Card.Black and Fk:getCardById(id).trueName ~= "slash"
        end)
        ai:sortCards(blacks, "keep_value")
        if #blacks > 0 then
          local card = Fk:cloneCard("analeptic", nil, nil, self.skill_name, { blacks[1] })
          if player:canUse(card) and player:canUseTo(card, player) then best, best_val = { { blacks[1] }, {}, "analeptic" }, 60 end
        end
      end
    end
    if not best and not table.contains(used, "sincere_treat") and player.maxHp >= 5 and Fk.all_card_types["sincere_treat"] then
      local fours = table.filter(hand, function(id) return Fk:getCardById(id):getNameLength() == 4 end)
      ai:sortCards(fours, "keep_value")
      if #fours > 0 then
        local card = Fk:cloneCard("sincere_treat", nil, nil, self.skill_name, { fours[1] })
        for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
          if player:canUseTo(card, p) then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = { p }, card = card }
            end) - ai:getCardValue(fours[1], "keep_value") / 10
            if v > best_val then best, best_val = { { fours[1] }, { p }, "sincere_treat" }, v end
          end
        end
      end
    end
    return best, best_val
  end,
})

return haoshou
