-- General: 郭缇萦 (tj088__guotiying)
-- Skill: 堪舆 (tj088__kanyu)
-- adapted from tenyear/pkg/tenyear_sp/skills/kanyu.lua (QML mark replaced by a plain counter mark)

local tj088__kanyu = fk.CreateSkill {
  name = "tj088__kanyu",
}

Fk:loadTranslationTable{
  ["tj088__kanyu"] = "堪舆",
  [":tj088__kanyu"] = "当一名角色判定前或当你受到伤害时，你可以观看牌堆顶与牌堆底的各一张牌，然后你可以获得其中任意张牌，并将其余牌以任意顺序置于牌堆顶，若你因此获得牌，本局游戏【闪电】对你生效的范围增加你以此法获得牌的花色点数。",

  ["@tj088__kanyu"] = "堪舆",
  ["#tj088__kanyu-split"] = "堪舆：你可分配其中的牌",

}

Fk:addPoxiMethod{
  name = "tj088__kanyu",
  card_filter = Util.TrueFunc,
  feasible = function(selected, data, extra_data)
    ---@cast data integer[][]
    ---@cast extra_data integer[][]
    if data[3][1] == extra_data[2][1] then
      return false
    end

    return true
  end,
}

local kanyuOnUse = function (self, event, target, player, data)
  ---@type string
  local skillName = tj088__kanyu.name
  local room = player.room

  local topCard = room:getNCards(1)
  local bottomCard = room:getNCards(1, "bottom")
  room:turnOverCardsFromDrawPile(player, { topCard[1], bottomCard[1] }, skillName, false)

  local result = room:askToArrangeCards(
    player,
    {
      skill_name = skillName,
      card_map = {
        {}, topCard, bottomCard,
        "prey", "Top", "Bottom"
      },
      prompt = "#tj088__kanyu-split",
      box_size = 0,
      max_limit = { 2, 2, 1 },
      min_limit = { 0, 0, 0 },
      poxi_type = "tj088__kanyu",
      default_choice = { {}, topCard, bottomCard },
    }
  )

  local toObtain, top, bottom = result[1], result[2], result[3]
  if #toObtain > 0 then
    local suits = {}
    local numbers = {}
    for _, id in ipairs(toObtain) do
      local card = Fk:getCardById(id)
      table.insert(suits, card:getSuitString())
      table.insert(numbers, card.number)
    end
    room:obtainCard(player, toObtain, false, fk.ReasonPrey, player, skillName)
    local patternMap = player:getTableMark("tj088__kanyu_map-noclear")
    for i = 1, #toObtain do
      patternMap[suits[i]] = patternMap[suits[i]] or {}
      table.insertIfNeed(patternMap[suits[i]], numbers[i])
    end

    room:setPlayerMark(player, "tj088__kanyu_map-noclear", patternMap)
    -- plain text mark (the tenyear QML mark box is not available here): number of suit+number combos that hit
    local count = 0
    for _, nums in pairs(patternMap) do
      count = count + #nums
    end
    room:setPlayerMark(player, "@tj088__kanyu", count)
  end

  if #top > 0 then
    room:returnCardsToDrawPile(player, top, skillName, "top", false)
  end
  if #bottom > 0 then
    room:returnCardsToDrawPile(player, bottom, skillName, "bottom", false)
  end
end

tj088__kanyu:addEffect(fk.StartJudge, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj088__kanyu.name)
  end,
  on_use = kanyuOnUse,
})

tj088__kanyu:addEffect(fk.DamageInflicted, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj088__kanyu.name)
  end,
  on_use = kanyuOnUse,
})

tj088__kanyu:addEffect(fk.FinishRetrial, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj088__kanyu_map-noclear") ~= 0 and data.reason == "lightning"
  end,
  on_refresh = function(self, event, target, player, data)
    local pattern = { ["else"] = "bad" }
    for suit, numbers in pairs(player:getTableMark("tj088__kanyu_map-noclear")) do
      local patternStr = tostring(Exppattern{ suit = { suit }, number = numbers })
      pattern[patternStr] = "good"
    end

    data.pattern = pattern
  end,
})

tj088__kanyu:addAcquireEffect(function(self, player)
  if player:getMark("tj088__kanyu_map-noclear") == 0 then
    local baseNumbers = {}
    for i = 2, 9 do
      table.insert(baseNumbers, i)
    end
    player.room:setPlayerMark(player, "tj088__kanyu_map-noclear", { ["spade"] = baseNumbers })
  end
end)

tj088__kanyu:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return tj088__kanyu
