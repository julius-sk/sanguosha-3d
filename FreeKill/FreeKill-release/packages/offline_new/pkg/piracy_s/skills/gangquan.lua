local gangquan = fk.CreateSkill{
  name = "ofl__gangquan",
}

Fk:loadTranslationTable {
  ["ofl__gangquan"] = "罡拳",
  [":ofl__gangquan"] = "若你使用的上一张牌为锦囊，你可以将一张装备牌当指定相邻角色为目标的火【杀】使用；"..
  "否则，你可以将一张锦囊牌当【决斗】使用。",

  ["#ofl__gangquan-fire__slash"] = "罡拳：将一张装备牌当指定相邻角色为目标的火【杀】使用",
  ["#ofl__gangquan-duel"] = "罡拳：将一张锦囊牌当【决斗】使用",
  ["@ofl__gangquan"] = "罡拳",

  ["$ofl__gangquan1"] = "此心澄澈，唯有拳意纵贯星河。",
  ["$ofl__gangquan2"] = "舍我血肉，以登极武之巅。",
}

gangquan:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash,duel",
  prompt = function(self, player)
    return "#ofl__gangquan-" .. player:getMark("@ofl__gangquan")
  end,
  handly_pile = true,
  filter_pattern = function (self, player, card_name)
    local name = player:getMark("@ofl__gangquan")
    if name == "fire__slash" then
      return {
        max_num = 1,
        min_num = 1,
        pattern = ".|.|.|.|.|equip",
      }
    elseif name == "duel" then
      return {
        max_num = 1,
        min_num = 1,
        pattern = ".|.|.|.|.|trick",
      }
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local name = player:getMark("@ofl__gangquan")
    local c = Fk:cloneCard(name)
    c.skillName = gangquan.name
    c:addSubcard(cards[1])
    if name == "fire__slash" then
      c.skill = Fk.skills["gangquan__slash_skill"]
    end
    return c
  end,
  before_use = function(self, player, use)
    if use.card.name == "fire__slash" then
      local c = Fk:cloneCard("fire__slash")
      c.skillName = gangquan.name
      c:addSubcard(use.card.subcards[1])
      use.card = c
      local room = player.room
      use.tos = table.filter(room.alive_players, function (p)
        return p ~= player and (p:getNextAlive() == player or player:getNextAlive() == p) and not player:isProhibited(p, c)
      end)
    end
  end,
  enabled_at_play = function(self, player)
    local name = player:getMark("@ofl__gangquan")
    if name == "duel" then
      return true
    elseif name == "fire__slash" then
      local slash = Fk:cloneCard("fire__slash")
      slash.skillName = gangquan.name
      if player:prohibitUse(slash) then return false end
      local next = player:getNextAlive()
      if next == player then return false end
      if not player:isProhibited(next, slash) and
        slash.skill:withinTimesLimit(player, Player.HistoryPhase, slash, "slash", next) then return true end
      for _, p in ipairs(Fk:currentRoom().alive_players) do
        if p:getNextAlive() == player then
          return not player:isProhibited(p, slash) and slash.skill:withinTimesLimit(player, Player.HistoryPhase, slash, "slash", p)
        end
      end
    end
  end,
  enabled_at_response = function(self, player, response)
    if response then return false end
    local name = player:getMark("@ofl__gangquan")
    local card = Fk:cloneCard(name)
    card.skillName = gangquan.name
    if not Exppattern:Parse(Fk.currentResponsePattern):match(card) then return false end
    if name == "fire__slash" then
      local extra_data = player:getMark("ofl__gangquan_extradata")
      if extra_data == 0 then
        extra_data = nil
      else
        extra_data.bypass_distances = true
      end
      local next = player:getNextAlive()
      if next == player then return false end
      if player:canUseTo(card, next, extra_data) then return true end
      for _, p in ipairs(Fk:currentRoom().alive_players) do
        if p:getNextAlive() == player then
          return player:canUseTo(card, p, extra_data)
        end
      end
    end
    return true
  end,
})

gangquan:addEffect(fk.HandleAskForPlayCard, {
  can_refresh = function(self, event, target, player, data)
    return data.user == player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "ofl__gangquan_extradata", data.extraData)
  end,
})

gangquan:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(gangquan.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    local name = "duel"
    if data.card.type == Card.TypeTrick then
      name = "fire__slash"
    end
    if player:getMark("@ofl__gangquan") ~= name then
      player.room:setPlayerMark(player, "@ofl__gangquan", name)
    end
  end,
})

gangquan:addAcquireEffect(function (self, player, is_death)
  local room = player.room
  local name = "duel"
  room.logic:getEventsByRule(GameEvent.UseCard, 1, function (e)
    if e.data.from == player then
      if e.data.card.type == Card.TypeTrick then
        name = "fire__slash"
      end
      return true
    end
  end, 1)
  room:setPlayerMark(player, "@ofl__gangquan", name)
end)

gangquan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@ofl__gangquan", 0)
end)

return gangquan