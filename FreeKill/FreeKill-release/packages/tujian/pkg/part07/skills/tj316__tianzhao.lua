-- General: 谋卑弥呼 (tj316__moubeimihu) / Skill: 天照 (tj316__tianzhao)
-- 图鉴原创
local tianzhao = fk.CreateSkill{
  name = "tj316__tianzhao",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj316__tianzhao"] = "天照",
  [":tj316__tianzhao"] = "转换技，每回合各限一次，当你的体力值变化后，阳：你可以弃置所有红色/所有黑色/所有奇数点数/所有偶数点数的手牌，选择一名有牌的其他角色交给你所有红色/所有黑色/所有奇数点数/所有偶数点数的牌，若其没有满足条件的牌或不执行此效果则受到你造成的X点伤害。（X为你已损失的体力值）阴：你可以将一张手牌当本轮未以此法使用过的普通锦囊牌使用，且结算完成后视为使用一张基本牌。",

  ["#tj316__tianzhao-yang"] = "天照：你可以弃置所有某类手牌，令一名其他角色交给你其所有同类牌，否则受到你造成的%arg点伤害",
  ["tj316__tianzhao_red"] = "红色",
  ["tj316__tianzhao_black"] = "黑色",
  ["tj316__tianzhao_odd"] = "奇数点数",
  ["tj316__tianzhao_even"] = "偶数点数",
  ["#tj316__tianzhao-choose"] = "天照：选择一名有牌的其他角色，其须交给你所有%arg牌，否则受到%arg2点伤害",
  ["tj316__tianzhao_give"] = "交给%src所有%arg牌",
  ["tj316__tianzhao_damage"] = "受到%src造成的%arg点伤害",
  ["#tj316__tianzhao-yin"] = "天照：你可以将一张手牌当本轮未以此法使用过的普通锦囊牌使用",
  ["#tj316__tianzhao-basic"] = "天照：视为使用一张基本牌",
}

local CATS = { "tj316__tianzhao_red", "tj316__tianzhao_black", "tj316__tianzhao_odd", "tj316__tianzhao_even" }

local function match(id, cat)
  local c = Fk:getCardById(id)
  if cat == CATS[1] then return c.color == Card.Red end
  if cat == CATS[2] then return c.color == Card.Black end
  if cat == CATS[3] then return c.number % 2 == 1 end
  return c.number > 0 and c.number % 2 == 0
end

tianzhao:addEffect(fk.HpChanged, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(tianzhao.name) or data.num == 0 then return end
    if player:getSwitchSkillState(tianzhao.name) == fk.SwitchYang then
      return player:getMark("tj316__tianzhao_yang-turn") == 0 and
        table.find(player.room:getOtherPlayers(player, false), function(p) return not p:isNude() end)
    else
      return player:getMark("tj316__tianzhao_yin-turn") == 0 and not player:isKongcheng()
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player:getSwitchSkillState(tianzhao.name) == fk.SwitchYang then
      local choices = table.simpleClone(CATS)
      table.insert(choices, "Cancel")
      local cat = room:askToChoice(player, {
        choices = choices, skill_name = tianzhao.name,
        prompt = "#tj316__tianzhao-yang:::" .. player:getLostHp(),
      })
      if cat == "Cancel" then return end
      local tos = room:askToChoosePlayers(player, {
        targets = table.filter(room:getOtherPlayers(player, false), function(p) return not p:isNude() end),
        min_num = 1, max_num = 1, skill_name = tianzhao.name,
        prompt = "#tj316__tianzhao-choose:::" .. cat .. ":" .. player:getLostHp(), cancelable = true,
      })
      if #tos == 0 then return end
      event:setCostData(self, { tos = tos, choice = cat, yang = true })
      return true
    else
      local used = player:getTableMark("tj316__tianzhao_names-round")
      local names = table.filter(Fk:getAllCardNames("t"), function(name)
        return not table.contains(used, name)
      end)
      if #names == 0 then return end
      local use = room:askToUseVirtualCard(player, {
        name = names,
        skill_name = tianzhao.name,
        prompt = "#tj316__tianzhao-yin",
        cancelable = true,
        card_filter = { n = 1, cards = player:getCardIds("h") },
        skip = true,
      })
      if use then
        event:setCostData(self, { extra_data = use, yang = false })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    if cost.yang then
      room:setPlayerMark(player, "tj316__tianzhao_yang-turn", 1)
      local cat, to = cost.choice, cost.tos[1]
      local mine = table.filter(player:getCardIds("h"), function(id)
        return match(id, cat) and not player:prohibitDiscard(id)
      end)
      if #mine > 0 then
        room:throwCard(mine, tianzhao.name, player, player)
      end
      if player.dead or to.dead then return end
      local theirs = table.filter(to:getCardIds("he"), function(id) return match(id, cat) end)
      local x = player:getLostHp()
      local all = { "tj316__tianzhao_give:" .. player.id .. "::" .. cat, "tj316__tianzhao_damage:" .. player.id .. "::" .. x }
      local choice = all[2]
      if #theirs > 0 then
        choice = room:askToChoice(to, { choices = all, skill_name = tianzhao.name })
      end
      if choice == all[1] then
        room:obtainCard(player, theirs, false, fk.ReasonGive, to, tianzhao.name)
      elseif x > 0 then
        room:damage{ from = player, to = to, damage = x, skillName = tianzhao.name }
      end
    else
      room:setPlayerMark(player, "tj316__tianzhao_yin-turn", 1)
      local use = cost.extra_data
      room:addTableMark(player, "tj316__tianzhao_names-round", use.card.name)
      room:useCard(use)
      if player.dead then return end
      room:askToUseVirtualCard(player, {
        name = Fk:getAllCardNames("b"),
        skill_name = tianzhao.name,
        prompt = "#tj316__tianzhao-basic",
        cancelable = true,
        extra_data = { bypass_times = true, extraUse = true },
      })
    end
  end,
})

-- AI (batch3): 阳: only when lost hp >= 1; pick the category costing us the fewest hand cards, target the enemy with
-- most cards; as the target: hand the cards over when they are few (<= 2) or the damage would be lethal.
-- 阴 (virtual trick / basic): engine helpers via the forwarded panel strategy.
local CATS = { "tj316__tianzhao_red", "tj316__tianzhao_black", "tj316__tianzhao_odd", "tj316__tianzhao_even" }
local function tzMatch(id, cat)
  local c = Fk:getCardById(id)
  if cat == CATS[1] then return c.color == Card.Red end
  if cat == CATS[2] then return c.color == Card.Black end
  if cat == CATS[3] then return c.number % 2 == 1 end
  return c.number > 0 and c.number % 2 == 0
end
tianzhao:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if choices[1]:startsWith("tj316__tianzhao_give") then
      local parts = choices[1]:split(":")
      local cat = parts[#parts]
      local x = tonumber(choices[2]:split(":")[#choices[2]:split(":")]) or 1
      local n = #table.filter(ai.player:getCardIds("he"), function(id) return tzMatch(id, cat) end)
      if n <= 2 or ai.player.hp <= x then return { choices[1] }, 1 end
      return { choices[2] }, 1
    end
    if ai.player:getLostHp() < 1 then return { "Cancel" }, 0 end
    local best, cost = nil, 999
    for _, c in ipairs(CATS) do
      if table.contains(choices, c) then
        local n = #table.filter(ai.player:getCardIds("h"), function(id) return tzMatch(id, c) end)
        if n < cost then best, cost = c, n end
      end
    end
    if best and cost <= 2 then return { best }, 1 end
    return { "Cancel" }, 0
  end,
})
tianzhao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and #p:getCardIds("he") > n then best, n = p, #p:getCardIds("he") end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tianzhao
