-- General: tj092__jieguojia (界郭嘉)  Skill: 遗计
-- 改编自界郭嘉〖遗计〗（标准版 yiji 的写法，freekill-core / GPL-3.0）：摸 X+1 张、至多给出两张；另加脱离濒死后发动一次〖百出〗。

local yiji = fk.CreateSkill {
  name = "tj092__yiji",
}

Fk:loadTranslationTable{
  ["tj092__yiji"] = "遗计",
  [":tj092__yiji"] = "当你受到1点伤害后，你可以摸X+1张牌（X为你损失的体力值），然后可以将至多两张牌交给其他角色。"..
  "你脱离濒死时，你可以发动一次〖百出〗。",

  ["#tj092__yiji-invoke"] = "遗计：是否摸 %arg 张牌？",
  ["#tj092__yiji-give"] = "遗计：你可以将至多两张牌交给其他角色",
  ["#tj092__yiji-baichu"] = "遗计：你可以发动一次〖百出〗（消耗谋略值视为使用一张锦囊）",
}

yiji:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yiji.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yiji.name,
      prompt = "#tj092__yiji-invoke:::" .. (player:getLostHp() + 1),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(player:getLostHp() + 1, yiji.name)
    if player.dead or player:isNude() or #room:getOtherPlayers(player, false) == 0 then return end
    room:askToYiji(player, {
      min_num = 0,
      max_num = 2,
      skill_name = yiji.name,
      targets = room:getOtherPlayers(player, false),
      cards = player:getCardIds("he"),
      prompt = "#tj092__yiji-give",
    })
  end,
})

-- 脱离濒死后：发动一次〖百出〗（谋略值、每回合每种一次的限制照常；此时无法使用【无懈可击】）
local cost = { known_both = 1, await_exhausted = 1, collateral = 2, chasing_near = 2, foresight = 3 }

local function names(player)
  local used = player:getTableMark("tj092__baichu-turn")
  local n = player:getMark("@tj092__moulve")
  local ret = {}
  for _, name in ipairs({ "known_both", "await_exhausted", "collateral", "chasing_near", "foresight" }) do
    if Fk.all_card_types[name] and cost[name] <= n and not table.contains(used, name) then
      local card = Fk:cloneCard(name)
      card.skillName = "tj092__baichu"
      if player:canUse(card, { bypass_times = true }) then
        table.insert(ret, name)
      end
    end
  end
  return ret
end

yiji:addEffect(fk.AfterDying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yiji.name) and not player.dead and
      player:hasSkill("tj092__baichu") and #names(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local use = player.room:askToUseVirtualCard(player, {
      name = names(player),
      skill_name = "tj092__baichu",
      prompt = "#tj092__yiji-baichu",
      cancelable = true,
      skip = true,
    })
    if use then
      event:setCostData(self, { use = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = event:getCostData(self).use
    room:removePlayerMark(player, "@tj092__moulve", cost[use.card.name] or 0)
    room:addTableMark(player, "tj092__baichu-turn", use.card.name)
    room:useCard(use)
  end,
})

-- AI：总是摸牌；分牌只给手牌最少的队友，自己至少留三张；脱离濒死后的〖百出〗交给〖百出〗的 AI 默认
local function yijiPlan(ai)
  if ai.mem.tj092_yiji ~= nil then return ai.mem.tj092_yiji end
  local to
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
  end
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value")
  local n = math.min(ai.data[4].max_num or 2, #ai.player:getCardIds("he") - 3, #cards)
  local plan = (to and n > 0) and { to, table.slice(cards, 1, n + 1) } or false
  ai.mem.tj092_yiji = plan
  return plan
end
yiji:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
yiji:addAI(Fk.Ltk.AI.newYijiStrategy {
  choose_cards = function(self, ai)
    local plan = yijiPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = yijiPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return yiji
