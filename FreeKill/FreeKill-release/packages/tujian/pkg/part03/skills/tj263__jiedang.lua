-- General: tj263__sunba (孙霸)  Skill: 结党
-- adapted from tenyear/pkg/tenyear_huicui/skills/jiedang.lua

local tj263__jiedang = fk.CreateSkill {
  name = "tj263__jiedang",
  derived_piles = "tj263__jiedang",
}

Fk:loadTranslationTable{
  ["tj263__jiedang"] = "结党",
  [":tj263__jiedang"] = "回合开始时，你可以令所有角色同时将任意张牌置于你的武将牌上（称为“结党”），因此失去牌的角色摸一张牌，你可以与失去牌最少的角色互换手牌或体力值。你于以下时机须移去一种类别的“结党”牌并摸等量的牌：1.当你进入濒死状态时；2.出牌阶段开始时；3.结束阶段。",

  ["#tj263__jiedang-ask"] = "结党：你可以将任意张牌置于 %src 武将牌上，摸一张牌",
  ["tj263__jiedang_basic"] = "基本牌（%arg张）",
  ["tj263__jiedang_trick"] = "锦囊牌（%arg张）",
  ["tj263__jiedang_equip"] = "装备牌（%arg张）",
  ["#tj263__jiedang-swap"] = "结党：你可以与一名失去牌最少的角色互换手牌或体力值",
  ["#tj263__jiedang-swap_choice"] = "结党：选择与 %dest 互换的项目",
  ["tj263__jiedang_swap_hand"] = "互换手牌",
  ["tj263__jiedang_swap_hp"] = "互换体力值",
  ["#tj263__jiedang-choice"] = "结党：请移去一种类别的“结党”牌，摸等量的牌",
}

tj263__jiedang:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj263__jiedang.name) and
      table.find(player.room.alive_players, function (p)
        return not p:isNude()
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:doIndicate(player, room.alive_players)
    local players = table.filter(room:getAlivePlayers(), function(p)
      return not p:isNude()
    end)
    if #players == 0 then return end
    -- all characters choose simultaneously
    local result = room:askToJointCards(player, {
      players = players,
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = tj263__jiedang.name,
      cancelable = true,
      prompt = "#tj263__jiedang-ask:" .. player.id,
    })
    local moves, lost = {}, {}
    for _, p in ipairs(players) do
      local cards = table.filter(result[p] or {}, function(id)
        return table.contains(p:getCardIds("he"), id)
      end)
      if #cards > 0 and not p.dead then
        lost[p] = #cards
        table.insert(moves, {
          ids = cards,
          from = p,
          to = player,
          toArea = Card.PlayerSpecial,
          moveReason = fk.ReasonPut,
          skillName = tj263__jiedang.name,
          specialName = tj263__jiedang.name,
          moveVisible = true,
          proposer = p,
        })
      end
    end
    if #moves == 0 then return end
    room:moveCards(table.unpack(moves))
    local min_num = 999
    for _, p in ipairs(players) do
      if lost[p] then
        min_num = math.min(min_num, lost[p])
        if not p.dead then
          p:drawCards(1, tj263__jiedang.name)
        end
      end
    end
    if player.dead then return end
    -- you may swap hand cards or hp with a character who lost the fewest cards
    local targets = table.filter(players, function(p)
      return p ~= player and not p.dead and lost[p] == min_num
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      skill_name = tj263__jiedang.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#tj263__jiedang-swap",
      cancelable = true,
    })
    if #to == 0 then return end
    to = to[1]
    local choice = room:askToChoice(player, {
      choices = { "tj263__jiedang_swap_hand", "tj263__jiedang_swap_hp" },
      skill_name = tj263__jiedang.name,
      prompt = "#tj263__jiedang-swap_choice::" .. to.id,
    })
    if choice == "tj263__jiedang_swap_hp" then
      local hp1, hp2 = player.hp, to.hp
      local n1, n2 = math.min(hp2, player.maxHp) - hp1, math.min(hp1, to.maxHp) - hp2
      if n1 ~= 0 then
        room:changeHp(player, n1, nil, tj263__jiedang.name)
      end
      if n2 ~= 0 and not to.dead then
        room:changeHp(to, n2, nil, tj263__jiedang.name)
      end
    else
      room:swapAllCards(player, { player, to }, tj263__jiedang.name)
    end
  end,
})

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.map({Card.TypeBasic, Card.TypeTrick, Card.TypeEquip}, function (t)
      return table.filter(player:getPile("tj263__jiedang"), function (id)
        return t == Fk:getCardById(id).type
      end)
    end)
    local all_choices = {
      "tj263__jiedang_basic:::"..#cards[1],
      "tj263__jiedang_trick:::"..#cards[2],
      "tj263__jiedang_equip:::"..#cards[3],
    }
    local choices = {}
    if #cards[1] > 0 then
      table.insert(choices, "tj263__jiedang_basic:::"..#cards[1])
    end
    if #cards[2] > 0 then
      table.insert(choices, "tj263__jiedang_trick:::"..#cards[2])
    end
    if #cards[3] > 0 then
      table.insert(choices, "tj263__jiedang_equip:::"..#cards[3])
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj263__jiedang.name,
      prompt = "#tj263__jiedang-choice"
    })
    local ids = cards[table.indexOf(all_choices, choice)]
    room:moveCardTo(ids, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, tj263__jiedang.name, nil, true, player)
    if not player.dead then
      player:drawCards(#ids, tj263__jiedang.name)
    end
  end,
}

tj263__jiedang:addEffect(fk.EnterDying, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj263__jiedang.name) and #player:getPile("tj263__jiedang") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

tj263__jiedang:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj263__jiedang.name) and #player:getPile("tj263__jiedang") > 0 and
      (player.phase == Player.Play or player.phase == Player.Finish)
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

-- AI
local swap_plan = {} -- 孙霸 id -> 互换选项（选人时定好，选项询问时取用）
tj263__jiedang:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- 所有角色同时置牌：孙霸自己和队友放一张最不值钱的手牌（放了摸一张，孙霸以后还能摸回），敌人不放。
tj263__jiedang:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return {}, 0 end
    local id = tonumber((ai.data[2] or ""):split(":")[2] or "")
    local owner = id and ai.room:getPlayerById(id)
    if not owner or not ai:isFriend(owner) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return table.contains(ai.player:getCardIds("h"), id)
    end)
    if #cards == 0 then cards = ai:getEnabledCards() end
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
-- 互换：体力用推演算收益；手牌只和敌人换，且对方至少多两张。
tj263__jiedang:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local me = ai.player
    local best, best_val, best_choice = nil, 60, nil
    for _, to in ipairs(ai:getEnabledTargets()) do
      local hp1, hp2 = me.hp, to.hp
      local n1, n2 = math.min(hp2, me.maxHp) - hp1, math.min(hp1, to.maxHp) - hp2
      local v = ai:getBenefitOfEvents(function(logic)
        if n1 ~= 0 then logic:changeHp(me, n1, nil, self.skill_name) end
        if n2 ~= 0 then logic:changeHp(to, n2, nil, self.skill_name) end
      end)
      if v > best_val then best, best_val, best_choice = to, v, "tj263__jiedang_swap_hp" end
      if ai:isEnemy(to) then
        local d = to:getHandcardNum() - me:getHandcardNum()
        if d >= 2 and d * 50 > best_val then best, best_val, best_choice = to, d * 50, "tj263__jiedang_swap_hand" end
      end
    end
    if not best then return {}, 0 end
    swap_plan[me.id] = best_choice
    return { best }, best_val
  end,
})
tj263__jiedang:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local plan = swap_plan[ai.player.id]
    if plan and table.contains(choices, plan) then return { plan }, 1 end
    -- 移去“结党”牌：选张数最多的一类（摸得最多）
    local best, n = choices[1], -1
    for _, c in ipairs(choices) do
      local k = tonumber(c:match(":::(%d+)$") or "")
      if k and k > n then best, n = c, k end
    end
    return { best }, 1
  end,
})

return tj263__jiedang
