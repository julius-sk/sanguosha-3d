-- General: 族钟繇 (tj034__zuzhongyao) / Skill: 承启 (tj034__chengqi)
-- adapted from ol/pkg/menfa/skills/chengqi.lua (FreeKill community package, GPL-3.0)
local tj034__chengqi = fk.CreateSkill{
  name = "tj034__chengqi",
}

-- 响应时机可用的牌名。不直接用 getViewAsCardNames：服务器端询问【无懈可击】时没有当前请求（current_request_handler 为空），它会报错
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

Fk:loadTranslationTable{
  ["tj034__chengqi"] = "承启",
  [":tj034__chengqi"] = "你可以将至少两张牌分别放在牌堆顶和牌堆底，视为使用一张你本回合未使用过且牌名字数不大于X的即时牌，若此虚拟牌的牌名字数为1，你令一名角色摸一张牌（X为转化前的牌的牌名字数之和）。",

  ["#tj034__chengqi"] = "承启：将至少两张牌分别置于牌堆顶和牌堆底，视为使用一张牌名字数不大于这些牌字数之和的即时牌",
  ["#tj034__chengqi-choose"] = "承启：令一名角色摸一张牌",

}

tj034__chengqi:addEffect("viewas", {
  prompt = "#tj034__chengqi",
  pattern = ".",
  filter_pattern = {
    min_num = 2,
    max_num = math.huge,
    pattern = ".",
  },
  interaction_helper = function(self, player, selected_cards)
    local n = 0
    for _, id in ipairs(selected_cards) do
      n = n + Fk:getCardById(id):getNameLength(true)
    end
    local all_names = table.filter(Fk:getAllCardNames("bt"), function(name)
      return n >= Fk.all_card_types[name]:getNameLength(true)
    end)
    local names = player:getViewAsCardNames(tj034__chengqi.name, all_names, selected_cards, player:getTableMark("tj034__chengqi-turn"))
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if #cards < 2 or not self.interaction.data then return end
    -- 牌面：这些牌分别放到牌堆顶和牌堆底，使用的是没有实体牌的虚拟牌
    local card = Fk:cloneCard(self.interaction.data, nil, nil, tj034__chengqi.name)
    card:addFakeSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    local cards = table.simpleClone(use.card.fake_subcards)
    local result = room:askToGuanxing(player, {
      cards = cards,
      top_limit = { 1, #cards - 1 },
      bottom_limit = { 1, #cards - 1 },
      skill_name = tj034__chengqi.name,
      skip = true,
    })
    local top, bottom = result.top, result.bottom
    if #top == 0 or #bottom == 0 then -- 兜底：至少各放一张
      top, bottom = { cards[1] }, table.slice(cards, 2, #cards + 1)
    end
    room:moveCards({
      ids = table.reverse(top), from = player, toArea = Card.DrawPile,
      moveReason = fk.ReasonPut, skillName = tj034__chengqi.name, proposer = player, moveVisible = false,
    }, {
      ids = bottom, from = player, toArea = Card.DrawPile,
      moveReason = fk.ReasonPut, skillName = tj034__chengqi.name, proposer = player, moveVisible = false,
      drawPilePosition = -1,
    })
    if use.card:getNameLength(true) == 1 then
      use.extra_data = use.extra_data or {}
      use.extra_data.tj034__chengqi_draw = player
    end
  end,
  enabled_at_response = function(self, player, response)
    return not response and
      #respNames(player, tj034__chengqi.name, Fk:getAllCardNames("bt"), player:getTableMark("tj034__chengqi-turn")) > 0
  end,
  enabled_at_nullification = function(self, player, data)
    return #player:getCardIds("he") > 1 and self:enabledAtResponse(player, false)
  end
})
tj034__chengqi:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and data.extra_data and data.extra_data.tj034__chengqi_draw == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = tj034__chengqi.name,
      prompt = "#tj034__chengqi-choose",
      cancelable = false,
    })[1]
    to:drawCards(1, tj034__chengqi.name)
  end,
})
tj034__chengqi:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj034__chengqi.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "tj034__chengqi-turn", data.card.trueName)
  end,
})

tj034__chengqi:addAcquireEffect(function(self, player, is_start)
  if not is_start and player.room.current == player then
    local room = player.room
    local mark = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local use = e.data
      if use.from == player then
        table.insertIfNeed(mark, use.card.trueName)
      end
    end, Player.HistoryTurn)
    room:setPlayerMark(player, "tj034__chengqi-turn", mark)
  end
end)

-- AI：出牌阶段受伤且手里没有【桃】时，用两张最不值钱的牌转化【桃】（字数1，再令手牌最少的队友摸一张）；
-- 响应（闪/桃/无懈）交给引擎默认方案。
tj034__chengqi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local p = ai.player
    if not p:isWounded() or table.contains(p:getTableMark("tj034__chengqi-turn"), "peach") then return nil end
    if table.find(p:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "peach" end) then return nil end
    local cards = p:getCardIds("he")
    if #cards < 2 or (p.hp > 2 and #cards < 4) then return nil end
    ai:sortCards(cards, "keep_value")
    local card = Fk:cloneCard("peach")
    card.skillName = self.skill_name
    if not p:canUse(card) or p:prohibitUse(card) then return nil end
    return { { cards[1], cards[2] }, {}, "peach" }, 100
  end,
})
tj034__chengqi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return { best or ai.player }, 1
  end,
})

return tj034__chengqi
