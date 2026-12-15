-- General: tj007__mouguojia (谋郭嘉)  Skill: 论势
-- adapted from tenyear/pkg/tenyear_mou/skills/lunshi.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：①只能响应其他角色使用的普通锦囊牌；新增②（手牌颜色均相同时弃置所有手牌，令该锦囊额外结算一次）。

local lunshi = fk.CreateSkill {
  name = "tj007__lunshi",
}

Fk:loadTranslationTable{
  ["tj007__lunshi"] = "论势",
  [":tj007__lunshi"] = "当其他角色使用普通锦囊牌时：①若你两种颜色的手牌数相同，你可以将一张手牌当不能被响应的【无懈可击】使用；②若你手牌数颜色均相同，你可以弃置所有手牌令该锦囊额外结算一次。",

  ["#tj007__lunshi"] = "论势：你可以将一张手牌当不能被响应的【无懈可击】使用",
  ["#tj007__lunshi-extra"] = "论势：是否弃置所有手牌，令 %dest 使用的%arg额外结算一次？",
}

---@param player Player
---@return integer, integer @ 红色、黑色手牌数
local function colors(player)
  local red, black = 0, 0
  for _, id in ipairs(player:getCardIds("h")) do
    local color = Fk:getCardById(id).color
    if color == Card.Black then
      black = black + 1
    elseif color == Card.Red then
      red = red + 1
    end
  end
  return red, black
end

-- ①：在无懈可击的询问里发动（被响应的牌须是其他角色使用的普通锦囊牌）
lunshi:addEffect("viewas", {
  anim_type = "control",
  pattern = "nullification",
  prompt = "#tj007__lunshi",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|hand",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    return Fk:cloneCard("nullification", nil, nil, lunshi.name, cards)
  end,
  before_use = function(self, player, use)
    use.disresponsiveList = table.simpleClone(player.room.players)
  end,
  enabled_at_play = Util.FalseFunc,
  enabled_at_response = function(self, player, response)
    if response or player:isKongcheng() then return end
    local red, black = colors(player)
    return red == black
  end,
  enabled_at_nullification = function(self, player, data)
    if not data or player:isKongcheng() then return false end
    local red, black = colors(player)
    return red == black and data.card and data.card:isCommonTrick() and data.from ~= player
  end,
})

-- ②
lunshi:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target ~= player and player:hasSkill(lunshi.name) and data.card:isCommonTrick() and not player:isKongcheng() then
      local red, black = colors(player)
      -- 手牌颜色均相同：全红或全黑（没有无色牌）
      return (red == player:getHandcardNum() or black == player:getHandcardNum()) and
        table.every(player:getCardIds("h"), function(id) return not player:prohibitDiscard(id) end)
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = lunshi.name,
      prompt = "#tj007__lunshi-extra::" .. target.id .. ":" .. data.card:toLogString(),
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:throwAllCards("h", lunshi.name)
    data.additionalEffect = (data.additionalEffect or 0) + 1
  end,
})

-- AI：①转化【无懈可击】走引擎默认（无真无懈时用最不值钱的手牌，只挡对己方不利的锦囊）。
--     ②只在友方使用对其有利的单体/摸牌锦囊、且自己手牌不超过 2 张时，弃光手牌让它多结算一次。
local lunshi_good = { ex_nihilo = true, snatch = true, dismantlement = true, duel = true, fire_attack = true }
lunshi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    local from = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    if not (from and ai:isFriend(from)) or ai.player:getHandcardNum() > 2 then return false end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local use = e and e.data
    if not (use and use.card and lunshi_good[use.card.trueName]) then return false end
    -- 目标不能有友方（拆/顺/决斗打到友方身上就不划算）；无中生有目标是使用者自己
    return not table.find(use.tos or {}, function(p) return p ~= from and ai:isFriend(p) end)
  end,
})

return lunshi
