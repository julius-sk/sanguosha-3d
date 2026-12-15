-- General: 界于吉 (tj284__jieyuji) / Skill: 蛊惑
-- adapted from ol/pkg/ol_ex/skills/guhuo.lua (GPL-3.0)
-- 判断：
--   * 先选牌名（每回合每个牌名限一次），使用前再声明花色；
--   * 「真」：牌名相同或花色相同；损失体力 ≥1 时牌名字数相同也算；≥2 时同为伤害牌 / 同为非伤害牌也算；
--   * 质疑成立（为真）时，质疑者弃置一张牌并失去 1 点体力（两者都执行），然后获得“缠怨”；
--   * 质疑不成立（为假）时，此牌无效（作废，进入弃牌堆）。
local guhuo = fk.CreateSkill {
  name = "tj284__guhuo",
  related_skills = { "tj284__chanyuan" },
}

Fk:loadTranslationTable{
  ["tj284__guhuo"] = "蛊惑",
  [":tj284__guhuo"] = "每回合每张牌名限一次，你可以将一张背置的手牌当任意一张你声明花色的即时牌使用或打出。所有其他玩家同时选择质疑与否，若无人质疑此牌必为“真”，若有人质疑则翻开此牌：若为“假”则此牌无效；若为“真”则所有质疑者需要选择弃置一张牌并失去1点体力，然后获得“缠怨”。",

  ["#tj284__guhuo"] = "蛊惑：将一张背置的手牌当任意即时牌使用或打出",
  ["#tj284__guhuo-suit"] = "蛊惑：声明此【%arg】的花色",
  ["#tj284__guhuo-ask"] = "蛊惑：%src 声称使用 %arg（%arg2），是否质疑？",
  ["#tj284__guhuo_declare"] = "%from 发动“蛊惑”，声明 %arg 的花色为 %arg2",
  ["#tj284__guhuo-discard"] = "蛊惑：你质疑失败，弃置一张牌（然后失去1点体力）",
  ["tj284__noquestion"] = "不质疑",
  ["tj284__question"] = "质疑",
}

local BACK = "@@tj331__anxian-inhand"

local function utf8len(s)
  local _, n = s:gsub("[^\128-\191]", "")
  return n
end

--- 背置的真实牌 real 能否算作声明的 name / suit 的「真」
local function isTrue(player, real, name, suit)
  local fake = Fk:cloneCard(name)
  if real.trueName == fake.trueName or real.suit == suit then return true end
  local lost = player:getLostHp()
  if lost >= 1 and utf8len(Fk:translate(real.trueName, "zh_CN")) == utf8len(Fk:translate(fake.trueName, "zh_CN")) then
    return true
  end
  if lost >= 2 and (real.is_damage_card and true or false) == (fake.is_damage_card and true or false) then
    return true
  end
  return false
end
guhuo.isTrue = isTrue

local SUITS = { "log_spade", "log_heart", "log_club", "log_diamond" }
local SUIT_VAL = { log_spade = Card.Spade, log_heart = Card.Heart, log_club = Card.Club, log_diamond = Card.Diamond }

guhuo:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic,trick",
  prompt = "#tj284__guhuo",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("bt")
    local used = player:getTableMark("tj284__guhuo_names-turn")
    all_names = table.filter(all_names, function(n) return not table.contains(used, Fk:cloneCard(n).trueName) end)
    local names = player:getViewAsCardNames(guhuo.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = false,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and
      Fk:getCardById(to_select):getMark(BACK) ~= 0
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = guhuo.name
    card:addFakeSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    local card_id = use.card.fake_subcards[1]
    local real = Fk:getCardById(card_id)
    room:addTableMarkIfNeed(player, "tj284__guhuo_names-turn", use.card.trueName)
    local suit = room:askToChoice(player, {
      choices = SUITS,
      skill_name = guhuo.name,
      prompt = "#tj284__guhuo-suit:::" .. use.card.name,
    })
    room:sendLog{ type = "#tj284__guhuo_declare", from = player.id, arg = use.card.name, arg2 = suit }
    use.extra_data = use.extra_data or {}
    use.extra_data.tj284__back = true
    room:moveCardTo(card_id, Card.Processing, nil, fk.ReasonPut, guhuo.name, nil, false, player)

    local canuse = true
    local players = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:hasSkill("tj284__chanyuan")
    end)
    if #players > 0 then
      local result = room:askToJointChoice(player, {
        players = players,
        choices = { "tj284__noquestion", "tj284__question" },
        skill_name = guhuo.name,
        prompt = "#tj284__guhuo-ask:" .. player.id .. "::" .. use.card.name .. ":" .. suit,
        send_log = true,
      })
      local questioners = table.filter(players, function(p) return result[p] == "tj284__question" end)
      if #questioners > 0 then
        player:showCards(card_id)
        if isTrue(player, real, use.card.name, SUIT_VAL[suit]) then
          room:setCardEmotion(card_id, "judgegood")
          for _, p in ipairs(questioners) do
            if not p.dead then
              room:askToDiscard(p, {
                min_num = 1,
                max_num = 1,
                include_equip = true,
                skill_name = guhuo.name,
                cancelable = false,
                prompt = "#tj284__guhuo-discard",
              })
            end
            if not p.dead then room:loseHp(p, 1, guhuo.name) end
            if not p.dead then
              room:setPlayerMark(p, "tj284__chanyuan_src", player.id)
              room:handleAddLoseSkills(p, "tj284__chanyuan")
            end
          end
        else
          room:setCardEmotion(card_id, "judgebad")
          canuse = false
        end
      end
    end

    if canuse then
      use.card:addSubcard(card_id)
      use.card.suit = SUIT_VAL[suit]
      use.card.color = (use.card.suit == Card.Heart or use.card.suit == Card.Diamond) and Card.Red or Card.Black
    else
      room:moveCardTo(card_id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, guhuo.name)
      return ""
    end
  end,
  enabled_at_play = function(self, player)
    return table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id):getMark(BACK) ~= 0 end) ~= nil
  end,
  enabled_at_response = function(self, player, response)
    return table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id):getMark(BACK) ~= 0 end) ~= nil
  end,
})

-- AI. Declaring the real suit of the face-down card always makes the use "true", so the AI is honest:
-- it remembers which back card it used and declares that card's suit.
local lastBack = {}   -- player id -> back card id chosen by think

local function backCards(ai)
  local ids = table.filter(ai.player:getCardIds("h"), function(id) return Fk:getCardById(id):getMark(BACK) ~= 0 end)
  ai:sortCards(ids, "keep_value")
  return ids
end

guhuo:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local ids = backCards(ai)
    if #ids == 0 then return nil end
    local spec = Fk.skills[self.skill_name]:interaction(player)
    if not spec then return nil end
    local id = ids[1]
    if ai.command ~= "PlayCard" then
      -- responding (闪/桃/无懈/打出...): first allowed name, no targets
      local name = spec.choices and spec.choices[1]
      if not name then return nil end
      lastBack[player.id] = id
      return { { id }, {}, name }
    end
    local best, best_val = nil, 0
    for _, name in ipairs(spec.choices or {}) do
      local card = Fk:cloneCard(name)
      card.skillName = self.skill_name
      if not card.is_passive and player:canUse(card) and not player:prohibitUse(card) then
        local options = {}
        local n = card:getSkill(player):getMinTargetNum(player)
        if n == 0 then
          options = { {} }
        elseif n == 1 then
          for _, p in ipairs(card:getAvailableTargets(player)) do table.insert(options, { p }) end
        end
        for _, tos in ipairs(options) do
          local sim = #tos > 0 and tos or card:getDefaultTarget(player)
          if #sim > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = sim, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
            if v > best_val then best, best_val = { { id }, tos, name }, v end
          end
        end
      end
    end
    if best then lastBack[player.id] = id end
    return best, best_val
  end,
})

-- suit declaration (the user) and doubt (the others)
guhuo:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj284__noquestion") then
      -- the user can always make it "true" by naming the real suit: never doubt
      return { "tj284__noquestion" }, 1
    end
    local ids = backCards(ai)
    local id = lastBack[ai.player.id]
    if not (id and table.contains(ids, id)) then id = nil end
    if not id then
      -- unknown card: pick the most common suit among back cards
      local count = {}
      for _, cid in ipairs(ids) do
        local s = Fk:getCardById(cid):getSuitString(true)
        count[s] = (count[s] or 0) + 1
      end
      local best, n = choices[1], 0
      for _, c in ipairs(choices) do
        if (count[c] or 0) > n then best, n = c, count[c] end
      end
      return { best }, 1
    end
    local suit = Fk:getCardById(id):getSuitString(true)
    if table.contains(choices, suit) then return { suit }, 1 end
    return { choices[1] }, 1
  end,
})

return guhuo
