-- General: 何太后 (tj290__hetaihou)
-- Skill: 蛇蝎 (tj290__shexie)
-- original
local shexie = fk.CreateSkill {
  name = "tj290__shexie",
}

Fk:loadTranslationTable{
  ["tj290__shexie"] = "蛇蝎",
  [":tj290__shexie"] = "每回合每项限一次，当一名角色使用包含①体力②武器③打出④距离的牌时，你可以弃置一张同样包含该内容的牌并令其失去一点体力，若牌名或花色相同，你摸两张牌。",

  ["#tj290__shexie-discard"] = "蛇蝎：你可以弃置一张牌面同样包含“%arg”的牌，令 %dest 失去1点体力",
}

local keywords = { "体力", "武器", "打出", "距离" }

--- whether the card's rule text contains the keyword
local function cardContains(card, word)
  local desc = Fk:translate(":" .. card.name, "zh_CN")
  return string.find(desc, word, 1, true) ~= nil
end

--- the first keyword (not yet used this turn) shared by the used card and one of player's discardable cards
---@return string?, integer[]?
local function getShexieInfo(player, used)
  local record = player:getTableMark("tj290__shexie-turn")
  for i, word in ipairs(keywords) do
    if not table.contains(record, i) and cardContains(used, word) then
      local ids = table.filter(player:getCardIds("he"), function (id)
        return not player:prohibitDiscard(id) and cardContains(Fk:getCardById(id), word)
      end)
      if #ids > 0 then
        return word, ids
      end
    end
  end
end

shexie:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shexie.name) and not target.dead and getShexieInfo(player, data.card) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local word, ids = getShexieInfo(player, data.card)
    if not word then return false end
    local cards = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = shexie.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj290__shexie-discard::" .. target.id .. ":" .. word,
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards, choice = table.indexOf(keywords, word) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    room:addTableMark(player, "tj290__shexie-turn", dat.choice)
    local card = Fk:getCardById(dat.cards[1])
    local same = card.trueName == data.card.trueName or
      (card.suit ~= Card.NoSuit and card.suit == data.card.suit)
    room:throwCard(dat.cards, shexie.name, player, player)
    if not target.dead then
      room:loseHp(target, 1, shexie.name)
    end
    if same and not player.dead then
      player:drawCards(2, shexie.name)
    end
  end,
})

-- AI：只对敌人发动；弃可弃牌里最不值钱的（能同名/同花色摸两张的优先），不弃【桃】。
shexie:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    if not to or not ai:isEnemy(to) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local used = e and e.data.card
    if used then
      local same = table.find(cards, function(id)
        local c = Fk:getCardById(id)
        return c.trueName == used.trueName or (c.suit ~= Card.NoSuit and c.suit == used.suit)
      end)
      if same then return { same }, 1 end
    end
    return { cards[1] }, 1
  end,
})

return shexie
