-- General: 界诸葛亮 (tj108__jiezhugeliang) / Skill: 破谋 (tj108__pomou)
-- 图鉴原创
local pomou = fk.CreateSkill {
  name = "tj108__pomou",
  derived_piles = "$tj108__star",
}

Fk:loadTranslationTable{
  ["tj108__pomou"] = "破谋",
  [":tj108__pomou"] = "1. 游戏开始时你摸7张牌，然后将7张牌扣置于你的武将牌上，称为“星”，当其他角色使用牌时，你可以移去一张牌名相同的“星”，然后此牌无效。如果颜色相同，你摸一张牌。2. 你可以将两张黑色牌当【国·无懈可击】或【草船借箭】使用。",

  ["$tj108__star"] = "星",
  ["#tj108__pomou-put"] = "破谋：将7张牌扣置于武将牌上，称为“星”",
  ["#tj108__pomou-invoke"] = "破谋：你可以移去一张同名的“星”，令 %dest 使用的%arg无效",
  ["#tj108__pomou"] = "破谋：将两张黑色牌当【国·无懈可击】或【草船借箭】使用",
}

local STAR = "$tj108__star"

pomou:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(pomou.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(7, pomou.name)
    if player.dead or player:isNude() then return end
    local n = math.min(7, #player:getCardIds("he"))
    local cards = room:askToCards(player, {
      min_num = n, max_num = n, include_equip = true,
      skill_name = pomou.name, prompt = "#tj108__pomou-put", cancelable = false,
    })
    player:addToPile(STAR, cards, false, pomou.name)
  end,
})

pomou:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(pomou.name) and
      table.find(player:getPile(STAR), function(id)
        return Fk:getCardById(id).trueName == data.card.trueName
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(player:getPile(STAR), function(id)
      return Fk:getCardById(id).trueName == data.card.trueName
    end)
    local cards = room:askToCards(player, {
      min_num = 1, max_num = 1, include_equip = false,
      pattern = tostring(Exppattern{ id = ids }),
      expand_pile = ids,
      skill_name = pomou.name,
      prompt = "#tj108__pomou-invoke::" .. target.id .. ":" .. data.card:toLogString(),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards, tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    local same = Fk:getCardById(id).color ~= Card.NoColor and Fk:getCardById(id).color == data.card.color
    room:moveCardTo(id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, pomou.name, nil, true, player)
    -- 此牌无效
    data.toCard = nil
    data:removeAllTargets()
    if same and not player.dead then
      player:drawCards(1, pomou.name)
    end
  end,
})

pomou:addEffect("viewas", {
  anim_type = "defensive",
  pattern = "nullification,borrow_arrows",
  prompt = "#tj108__pomou",
  interaction = function(self, player)
    local all_names = { "heg__nullification", "borrow_arrows" }
    local names = table.filter(all_names, function(n) return Fk.all_card_types[n] ~= nil end)
    if Fk.currentResponsePattern then
      local exp = Exppattern:Parse(Fk.currentResponsePattern)
      names = table.filter(names, function(n)
        local c = Fk:cloneCard(n)
        c.skillName = pomou.name
        return exp:match(c) and not player:prohibitUse(c)
      end)
    end
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < 2 and Fk:getCardById(to_select).color == Card.Black
  end,
  view_as = function(self, player, cards)
    if #cards ~= 2 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = pomou.name
    card:addSubcards(cards)
    return card
  end,
  enabled_at_play = Util.FalseFunc,
  enabled_at_response = function(self, player, response)
    return not response and #table.filter(player:getCardIds("he"), function(id)
      return Fk:getCardById(id).color == Card.Black
    end) > 1
  end,
})

-- AI：开局把最不值钱的手牌扣成“星”（不够才用装备）；敌人用牌时有同名“星”就让它无效
pomou:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local prompt = ai.data[2] or ""
    local cards = ai:getEnabledCards()
    if prompt:startsWith("#tj108__pomou-put") then
      local hand = table.filter(cards, function(id) return table.contains(ai.player:getCardIds("h"), id) end)
      local equip = table.filter(cards, function(id) return not table.contains(hand, id) end)
      ai:sortCards(hand, "keep_value")
      return table.slice(table.connect(hand, equip), 1, data.min_num + 1), 1
    end
    local id = tonumber(prompt:split(":")[3] or "")
    local to = id and ai.room:getPlayerById(id)
    if not (to and ai:isEnemy(to)) or #cards == 0 then return {}, 0 end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local color = e and e.data.card.color
    local same = table.find(cards, function(c) return Fk:getCardById(c).color == color end)
    return { same or cards[1] }, 1
  end,
})

return pomou
