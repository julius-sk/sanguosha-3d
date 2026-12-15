local leiluan = fk.CreateSkill {
  name = "ofl__leiluan",
}

Fk:loadTranslationTable {
  ["ofl__leiluan"] = "累卵",
  [":ofl__leiluan"] = "你可以将X张牌当一张你本轮未使用过的基本牌使用（X为已连环的角色数且至少为1）。" ..
  "若你以此法失去最后的手牌，你摸两张牌并从弃牌堆获得一张锦囊牌，此技能失效直到你下次受到伤害。",

  ["#ofl__leiluan"] = "累卵：你可以将%arg张牌当基本牌使用",
  ["#ofl__leiluan-prey"] = "累卵：获得其中一张牌",
  ["@@ofl__leiluan"] = "累卵已失效",

  ["$ofl__leiluan1"] = "丞相外宽内忌，为其所恶，如于刀山起舞。",
  ["$ofl__leiluan2"] = "久立猛虎之侧，待虎醒时，恐丧于虎口。",
}

local function leiluanCount()
  local n = #table.filter(Fk:currentRoom().alive_players, function(p)
    return p.chained
  end)
  return math.max(n, 1)
end

leiluan:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = function(self, player)
    return "#ofl__leiluan:::" .. leiluanCount()
  end,
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(leiluan.name, all_names, nil, player:getTableMark("ofl__leiluan-round"))
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  handly_pile = true,
  filter_pattern = function(self, player, card_name)
    local x = leiluanCount()
    return {
      max_num = x,
      min_num = x,
      pattern = ".",
    }
  end,
  view_as = function(self, player, cards)
    if not self.interaction.data or #cards ~= leiluanCount() then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcards(cards)
    card.skillName = leiluan.name
    return card
  end,
  before_use = function(self, player, use)
    if not player:isKongcheng() and
        table.every(player:getCardIds("h"), function(id)
          return table.contains(use.card.subcards, id)
        end) then
      use.extra_data = use.extra_data or {}
      use.extra_data.ofl__leiluan = player
    end
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@@ofl__leiluan") == 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:getMark("@@ofl__leiluan") == 0 and
      #player:getViewAsCardNames(leiluan.name, Fk:getAllCardNames("b"), nil, player:getTableMark("ofl__leiluan-round")) > 0
  end,
})

leiluan:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.extra_data and data.extra_data.ofl__leiluan == player and player:hasSkill(leiluan.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, leiluan.name)
    if player.dead then return end
    local cards = table.filter(room.discard_pile, function (id)
      return Fk:getCardById(id).type == Card.TypeTrick
    end)
    if #cards > 0 then
      local card = room:askToChooseCard(player, {
        target = player,
        flag = { card_data = { { "pile_discard", cards } } },
        skill_name = leiluan.name,
        prompt = "#ofl__leiluan-prey",
      })
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, leiluan.name, nil, true, player)
      if player.dead then return end
    end
    if player:hasSkill(leiluan.name, true) then
      room:setPlayerMark(player, "@@ofl__leiluan", 1)
    end
  end,
})

leiluan:addEffect(fk.Damaged, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(leiluan.name) and player:getMark("@@ofl__leiluan") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@ofl__leiluan", 0)
  end,
})

leiluan:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(leiluan.name, true) and data.card.type == Card.TypeBasic
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMark(player, "ofl__leiluan-round", data.card.trueName)
  end,
})

leiluan:addAcquireEffect(function(self, player, is_start)
  if not is_start then
    local room = player.room
    local names = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local use = e.data
      if use.from == player and use.card.type == Card.TypeBasic then
        table.insertIfNeed(names, use.card.trueName)
      end
    end, Player.HistoryRound)
    room:setPlayerMark(player, "ofl__leiluan-round", names)
  end
end)

leiluan:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "ofl__leiluan-round", 0)
  player.room:setPlayerMark(player, "@@ofl__leiluan", 0)
end)

return leiluan
