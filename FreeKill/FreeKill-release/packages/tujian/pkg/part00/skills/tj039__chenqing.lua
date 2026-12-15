-- General: 魏蔡文姬 (tj039__weicaiwenji)
-- Skill: 陈情 (tj039__chenqing)
-- adapted from sp/pkg/sp/skills/chenqing.lua (GPL-3.0)
local tj039__chenqing = fk.CreateSkill {
  name = "tj039__chenqing",
}

Fk:loadTranslationTable {
  ["tj039__chenqing"] = "陈情",
  [":tj039__chenqing"] = "每轮限一次，当有角色进入濒死状态时，你可以令一名角色摸四张牌，然后弃置四张牌，若其以此法弃置的四张牌花色均不同，其视为对濒死状态的角色使用一张【桃】。",

  ["#tj039__chenqing-choose"] = "陈情：令一名角色摸四张牌然后弃四张牌，若花色各不相同视为对 %dest 使用【桃】",
  ["#tj039__chenqing-discard"] = "陈情：弃置四张牌，若花色各不相同则视为对 %dest 使用【桃】",
}

tj039__chenqing:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj039__chenqing.name) and player:usedSkillTimes(tj039__chenqing.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = room.alive_players
    local to = room:askToChoosePlayers(player, {
      skill_name = tj039__chenqing.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#tj039__chenqing-choose::"..target.id,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    to:drawCards(4, tj039__chenqing.name)
    if to.dead then return end
    local cards = room:askToDiscard(to, {
      min_num = 4,
      max_num = 4,
      include_equip = true,
      skill_name = tj039__chenqing.name,
      cancelable = false,
      prompt = "#tj039__chenqing-discard::"..target.id,
      skip = true,
    })
    local suits = {}
    for _, id in ipairs(cards) do
      table.insertIfNeed(suits, Fk:getCardById(id).suit)
    end
    table.removeOne(suits, Card.NoSuit)
    room:throwCard(cards, tj039__chenqing.name, to, to)
    if #suits == 4 and not target.dead then
      room:useVirtualCard("peach", nil, to, target, tj039__chenqing.name)
    end
  end,
})

-- AI：只救友方（含自己）；让手牌最多的友方摸四弃四（更容易凑齐四种花色）。
-- 弃牌：救友方时尽量弃四种花色，救敌方时避免四种花色；其余按价值从低到高。
local function dyingOf(ai)
  local parts = (ai.data[2] or ""):split(":")
  return parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
end
tj039__chenqing:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local dying = dyingOf(ai)
    if not (dying and ai:isFriend(dying)) then return {}, 0 end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
tj039__chenqing:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local dying = dyingOf(ai)
    local save = dying and ai:isFriend(dying)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local pick, suits = {}, {}
    for _, id in ipairs(cards) do
      local s = Fk:getCardById(id).suit
      if save and s ~= Card.NoSuit and not suits[s] then
        suits[s] = true
        table.insert(pick, id)
      end
    end
    if not save then
      -- 先拿一张，再只拿与已选花色重复的，凑不出四种花色
      for _, id in ipairs(cards) do
        if #pick >= data.min_num then break end
        local s = Fk:getCardById(id).suit
        if #pick == 0 or suits[s] then suits[s] = true table.insert(pick, id) end
      end
    end
    for _, id in ipairs(cards) do
      if #pick >= data.min_num then break end
      if not table.contains(pick, id) then table.insert(pick, id) end
    end
    return table.slice(pick, 1, data.min_num + 1), 0
  end,
})

return tj039__chenqing
