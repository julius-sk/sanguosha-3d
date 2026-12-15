-- General: tj360__zhangshiping (张世平)  Skill: tj360__binji (镔济)
-- adapted from tenyear/pkg/tenyear_huicui/skills/binji.lua (GPL-3.0)
local tj360__binji = fk.CreateSkill {
  name = "tj360__binji",
}

Fk:loadTranslationTable{
  ["tj360__binji"] = "镔济",
  [":tj360__binji"] = "每轮开始时，你可以摸三张牌，然后交给至多三名其他角色各一张牌，这些角色失去这些牌时从牌堆或弃牌堆随机获得一张武器牌，然后你摸一张牌。",

  ["#tj360__binji-give"] = "镔济：你可以交给至多三名其他角色各一张牌",
  ["@@tj360__binji-inhand"] = "镔济",

}

tj360__binji:addEffect(fk.RoundStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj360__binji.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(3, tj360__binji.name)
    -- 「交给至多三名其他角色各一张牌」：逐个询问（每次一张牌、一名还没给过的角色，可随时停止）。
    -- 原先用引擎的 askToYiji（分配牌面板），电脑在这个面板上会回复空目标，引擎随即报错，所以改为逐个询问。
    local given = {}
    for _ = 1, 3 do
      if player.dead or player:isNude() then break end
      local targets = table.filter(room:getOtherPlayers(player, false), function(p) return not table.contains(given, p) end)
      if #targets == 0 then break end
      local tos, cards = room:askToChooseCardsAndPlayers(player, {
        min_card_num = 1, max_card_num = 1, min_num = 1, max_num = 1,
        targets = targets, skill_name = tj360__binji.name,
        prompt = "#tj360__binji-give", cancelable = true, will_throw = false,
      })
      if #tos == 0 or #cards == 0 then break end
      table.insert(given, tos[1])
      room:moveCardTo(cards, Card.PlayerHand, tos[1], fk.ReasonGive, tj360__binji.name, nil, false, player,
        { "@@tj360__binji-inhand", player.id })
    end
  end,
})

tj360__binji:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player.dead then return end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.beforeCard:getMark("@@tj360__binji-inhand") ~= 0 then
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    local map = {}
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          local pid = info.beforeCard:getMark("@@tj360__binji-inhand")
          if pid ~= 0 then
            n = n + 1
            local p = room:getPlayerById(pid)
            map[p] = map[p] or 0
            map[p] = map[p] + 1
          end
        end
      end
    end
    local cards = room:getCardsFromPileByRule(".|.|.|.|.|weapon", n)
    if #cards < n then
      table.insertTable(cards, room:getCardsFromPileByRule(".|.|.|.|.|weapon", n - #cards, "discardPile"))
    end
    if #cards > 0 then
      room:obtainCard(player, cards, false, fk.ReasonJustMove, player, tj360__binji.name)
    end
    for _, p in ipairs(room:getAlivePlayers()) do
      if map[p] and not p.dead then
        p:drawCards(map[p], tj360__binji.name)
      end
    end
  end,
})

-- AI: always draw; then hand my cheapest non-peach card to each friend not served yet (no enemies).
tj360__binji:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
local function binjiPlan(ai)
  if ai.mem.tj360_binji ~= nil then return ai.mem.tj360_binji end
  local plan = false
  local friend = table.find(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
  local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
  if friend and #cards > 0 then
    ai:sortCards(cards, "keep_value")
    plan = { friend, cards[1] }
  end
  ai.mem.tj360_binji = plan
  return plan
end
tj360__binji:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = binjiPlan(ai)
    if not plan then return nil, 0 end
    return { plan[2] }, 1
  end,
  choose_players = function(self, ai)
    local plan = binjiPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return tj360__binji
