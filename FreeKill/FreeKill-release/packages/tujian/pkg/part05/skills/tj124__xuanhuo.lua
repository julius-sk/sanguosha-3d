-- General: 界法正 (tj124__jiefazheng) / Skill: 眩惑
-- 原创实现。判断：
--   * 你先选拿牌的角色并交给其两张手牌，再选另一名其他角色；
--   * 「任意副类别【杀】」：普通、火、雷、冰、毒等当前牌堆里有的【杀】牌名都可选；
--   * 拿牌的角色选择「交出所有手牌」时手牌可以为空（那就什么也不交）。
local xuanhuo = fk.CreateSkill {
  name = "tj124__xuanhuo",
}

Fk:loadTranslationTable{
  ["tj124__xuanhuo"] = "眩惑",
  [":tj124__xuanhuo"] = "摸牌阶段结束时，你可以选择两名其他角色，将两张手牌交给其中一名角色，然后该角色选择将所有手牌交给你，或视为对另一名其他角色使用一张无距离限制的任意副类别【杀】或【决斗】。",

  ["#tj124__xuanhuo-give"] = "眩惑：选择两张手牌和一名其他角色，将牌交给其",
  ["#tj124__xuanhuo-other"] = "眩惑：选择另一名其他角色（%dest 可以视为对其使用【杀】或【决斗】）",
  ["tj124__xuanhuo_all"] = "将所有手牌交给 %src",
  ["tj124__xuanhuo_use"] = "视为对 %dest 使用【杀】或【决斗】",
  ["#tj124__xuanhuo-use"] = "眩惑：视为对 %dest 使用一张【杀】或【决斗】（无距离限制）",
}

-- 可用的牌名，以及 user 能否视为对 victim 使用其中一张（用户 2026-12-14：不能成为目标的角色不能选；
-- 用不了时只能交出所有手牌）
local function xuanhuoNames()
  local names = table.filter(Fk:getAllCardNames("b"), function(n) return Fk:cloneCard(n).trueName == "slash" end)
  table.insert(names, "duel")
  return names
end

local function canXuanhuo(user, victim)
  if user.dead or victim.dead or user == victim then return false end
  for _, n in ipairs(xuanhuoNames()) do
    local c = Fk:cloneCard(n)
    c.skillName = "tj124__xuanhuo"
    if user:canUseTo(c, victim, { bypass_distances = true, bypass_times = true }) then return true end
  end
  return false
end

xuanhuo:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xuanhuo.name) and player.phase == Player.Draw and
      player:getHandcardNum() >= 2 and #player.room:getOtherPlayers(player, false) >= 2
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 2,
      max_card_num = 2,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".|.|.|hand",
      skill_name = xuanhuo.name,
      prompt = "#tj124__xuanhuo-give",
      cancelable = true,
      will_throw = false,
    })
    if #tos == 1 and #cards == 2 then
      local others = table.filter(room:getOtherPlayers(player, false), function(p) return p ~= tos[1] end)
      -- 只能选拿牌角色能视为使用【杀】或【决斗】的角色；一个都没有时仍可任选（之后只能交手牌）
      local legal = table.filter(others, function(p) return canXuanhuo(tos[1], p) end)
      if #legal > 0 then others = legal end
      local victim = room:askToChoosePlayers(player, {
        targets = others,
        min_num = 1,
        max_num = 1,
        skill_name = xuanhuo.name,
        prompt = "#tj124__xuanhuo-other::" .. tos[1].id,
        cancelable = true,
      })[1]
      if victim then
        event:setCostData(self, { tos = { tos[1], victim }, cards = cards })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to, victim = dat.tos[1], dat.tos[2]
    room:moveCardTo(dat.cards, Card.PlayerHand, to, fk.ReasonGive, xuanhuo.name, nil, false, player)
    if to.dead then return end
    local names = table.filter(xuanhuoNames(), function(n)
      local c = Fk:cloneCard(n)
      c.skillName = xuanhuo.name
      return to:canUseTo(c, victim, { bypass_distances = true, bypass_times = true })
    end)
    local choices = { "tj124__xuanhuo_all:" .. player.id }
    if not victim.dead and #names > 0 then table.insert(choices, 1, "tj124__xuanhuo_use::" .. victim.id) end
    local choice = room:askToChoice(to, { choices = choices, skill_name = xuanhuo.name })
    local used
    if choice:startsWith("tj124__xuanhuo_use") then
      used = room:askToUseVirtualCard(to, {
        name = names,
        skill_name = xuanhuo.name,
        prompt = "#tj124__xuanhuo-use::" .. victim.id,
        cancelable = false,
        extra_data = { bypass_distances = true, bypass_times = true, exclusive_targets = { victim.id } },
      })
    end
    if not used and not choice:startsWith("tj124__xuanhuo_use") then
      local ids = to:getCardIds("h")
      if #ids > 0 and not player.dead then
        room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonGive, xuanhuo.name, nil, false, to)
      end
    end
  end,
})

-- AI：把两张最不值钱的手牌交给手牌最少的友方，另一名角色选体力最低的敌人（友方视为对其出【杀】/【决斗】）。
--     没有友方或敌人就不发动。被交牌的角色：另一名是敌人（或交出的手牌很多）就出牌，否则交出手牌。
local function xuanhuoPlan(ai)
  if ai.mem.tj124_xuanhuo ~= nil then return ai.mem.tj124_xuanhuo end
  local plan, friend = false, nil
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (not friend or p:getHandcardNum() < friend:getHandcardNum()) then friend = p end
  end
  local cards = ai:getEnabledCards()
  if friend and #cards >= 2 and table.find(ai.room.alive_players, function(p) return ai:isEnemy(p) end) then
    ai:sortCards(cards, "keep_value")
    plan = { friend, { cards[1], cards[2] } }
  end
  ai.mem.tj124_xuanhuo = plan
  return plan
end

xuanhuo:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = xuanhuoPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = xuanhuoPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

xuanhuo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

xuanhuo:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local use, all
    for _, c in ipairs(ai.data[1]) do
      if c:startsWith("tj124__xuanhuo_use") then use = c else all = c end
    end
    if use then
      local victim = ai.room:getPlayerById(tonumber(use:split(":")[3]))
      if victim and (not ai:isFriend(victim) or ai.player:getHandcardNum() >= 4) then return { use }, 1 end
    end
    return { all or ai.data[1][1] }, 0
  end,
})

-- 视为使用【杀】/【决斗】（askToUseVirtualCard → virtual_viewas，先找到这里）：逐个牌名模拟，挑收益最高的
xuanhuo:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local extra = ai.data[4] or {}
    local best, best_val = nil, -100000
    for _, name in ipairs(extra.choices or {}) do
      local card = Fk:cloneCard(name)
      card.skillName = self.skill_name
      for _, p in ipairs(card:getAvailableTargets(ai.player, extra)) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = { {}, { p }, name }, v end
      end
    end
    return best, best_val
  end,
})

return xuanhuo
