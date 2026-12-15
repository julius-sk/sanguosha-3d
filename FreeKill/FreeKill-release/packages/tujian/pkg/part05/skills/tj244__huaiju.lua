-- General: 谋陆绩 (tj244__mouluji) / Skill: 怀橘
-- 原创实现。判断：
--   * “橘”的效果在任一存活角色拥有怀橘时对所有有“橘”的角色生效；
--   * 防止伤害后二选一：将一张牌当本回合（任何角色）使用过的一张即时牌（基本牌或普通锦囊）使用；
--     或重铸至多 X 张牌（X 为移去这枚“橘”后场上“橘”的总数，至少重铸一张，X 为 0 时不能选这项）。
local huaiju = fk.CreateSkill {
  name = "tj244__huaiju",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj244__huaiju"] = "怀橘",
  [":tj244__huaiju"] = "锁定技，游戏开始时，你获得3个“橘”标记：1.有“橘”的角色手牌上限增加“橘”数，当其受到伤害时，防止此伤害并移去1个“橘”，然后其将一张牌当本回合使用过的一张即时牌使用或重铸至多场上“橘”标记数量的牌；2.有“橘”的角色的摸牌阶段，其多摸“橘”数张牌。",

  ["@tj244__orange"] = "橘",
  ["tj244__huaiju_use"] = "将一张牌当本回合使用过的即时牌使用",
  ["tj244__huaiju_recast"] = "重铸至多%arg张牌",
  ["#tj244__huaiju-use"] = "怀橘：将一张牌当本回合使用过的一张即时牌使用",
  ["#tj244__huaiju-recast"] = "怀橘：重铸至多 %arg 张牌",
}

local MARK = "@tj244__orange"

local function active(room)
  return table.find(room.alive_players, function(p) return p:hasSkill(huaiju.name) end) ~= nil
end

local function totalOranges(room)
  local n = 0
  for _, p in ipairs(room.alive_players) do n = n + p:getMark(MARK) end
  return n
end

huaiju:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huaiju.name)
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, MARK, 3)
  end,
})

huaiju:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    -- 由第一个有怀橘的存活角色结算
    if not player:hasSkill(huaiju.name) or target:getMark(MARK) == 0 then return false end
    local first = table.find(player.room:getAlivePlayers(), function(p) return p:hasSkill(huaiju.name) end)
    return first == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    room:removePlayerMark(target, MARK, 1)
    if target.dead or target:isNude() then return end
    local names = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
      local c = e.data.card
      if c.type == Card.TypeBasic or (c.type == Card.TypeTrick and c.sub_type ~= Card.SubtypeDelayedTrick) then
        table.insertIfNeed(names, c.name)
      end
    end, Player.HistoryTurn)
    local x = totalOranges(room)
    local choices = {}
    if #names > 0 then table.insert(choices, "tj244__huaiju_use") end
    if x > 0 then table.insert(choices, "tj244__huaiju_recast:::" .. x) end
    if #choices == 0 then return end
    local choice = room:askToChoice(target, { choices = choices, skill_name = huaiju.name })
    if choice == "tj244__huaiju_use" then
      room:askToUseVirtualCard(target, {
        name = names,
        skill_name = huaiju.name,
        prompt = "#tj244__huaiju-use",
        cancelable = true,
        card_filter = { n = 1 },
        extra_data = { bypass_times = true },
      })
    else
      local cards = room:askToCards(target, {
        min_num = 1,
        max_num = x,
        include_equip = true,
        skill_name = huaiju.name,
        prompt = "#tj244__huaiju-recast:::" .. x,
        cancelable = true,
      })
      if #cards > 0 then room:recastCard(cards, target, huaiju.name) end
    end
  end,
})

huaiju:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark(MARK) > 0 and active(player.room)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.n = data.n + player:getMark(MARK)
  end,
})

huaiju:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:getMark(MARK) > 0 and active(Fk:currentRoom()) then
      return player:getMark(MARK)
    end
  end,
})

-- AI：防伤后优先重铸（askToUseVirtualCard 走 virtual_viewas，电脑没有可用策略，选了也只会取消）
huaiju:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    for _, c in ipairs(choices) do
      if c:find("tj244__huaiju_recast", 1, true) then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})

-- 重铸：手牌里不值钱的牌（不重铸桃/闪/无懈），至多 X 张
huaiju:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local keep = { peach = true, jink = true, nullification = true, analeptic = true }
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return table.contains(ai.player:getCardIds("h"), id) and not keep[Fk:getCardById(id).trueName]
    end)
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, (data.num or 1) + 1), 1
  end,
})

return huaiju
