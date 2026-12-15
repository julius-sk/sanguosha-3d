-- General: 谋孙休 (tj225__mousunxiu) / Skill: 诛灭 (tj225__zhumie)
-- 图鉴原创
local zhumie = fk.CreateSkill{
  name = "tj225__zhumie",
}

Fk:loadTranslationTable{
  ["tj225__zhumie"] = "诛灭",
  [":tj225__zhumie"] = "准备阶段或当你受到伤害时，你可以令一名有牌的其他角色选择一项：1.弃置X（X初始为1）张牌并获得一个“诛”标记直到其下个回合开始（有“诛”的角色受到伤害时，移去“诛”，此伤害+1，“诛”可叠加）；2.令你获得其装备区里的所有牌（至少一张），然后X加1。",

  ["#tj225__zhumie-choose"] = "诛灭：你可以令一名有牌的其他角色选择：弃置%arg张牌并获得“诛”，或令你获得其装备区所有牌",
  ["tj225__zhumie_discard"] = "弃置%arg张牌并获得一个“诛”",
  ["tj225__zhumie_give"] = "令%src获得你装备区里的所有牌",
  ["@tj225__zhumie_zhu"] = "诛",
  ["@tj225__zhumie_x"] = "诛灭",
}

local function getX(player)
  return 1 + player:getMark("tj225__zhumie_add")
end

local spec = {
  anim_type = "control",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p) return not p:isNude() end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets, min_num = 1, max_num = 1,
      skill_name = zhumie.name, prompt = "#tj225__zhumie-choose:::" .. getX(player), cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local x = getX(player)
    local all = { "tj225__zhumie_discard:::" .. x, "tj225__zhumie_give:" .. player.id }
    local choices = {}
    local discardable = table.filter(to:getCardIds("he"), function(id) return not to:prohibitDiscard(id) end)
    if #discardable >= x then table.insert(choices, all[1]) end
    if #to:getCardIds("e") > 0 then table.insert(choices, all[2]) end
    -- 两项都做不到（牌不够 X 张又没有装备）：尽量弃置并获得“诛”
    local choice = #choices > 0 and room:askToChoice(to, { choices = choices, all_choices = all, skill_name = zhumie.name }) or all[1]
    if choice == all[1] then
      room:askToDiscard(to, {
        min_num = math.min(x, #discardable), max_num = math.min(x, #discardable), include_equip = true,
        skill_name = zhumie.name, cancelable = false,
      })
      if not to.dead then
        room:addPlayerMark(to, "@tj225__zhumie_zhu", 1)
      end
    else
      room:obtainCard(player, to:getCardIds("e"), true, fk.ReasonPrey, player, zhumie.name)
      if not player.dead then
        room:addPlayerMark(player, "tj225__zhumie_add", 1)
        room:setPlayerMark(player, "@tj225__zhumie_x", getX(player))
      end
    end
  end,
}

zhumie:addEffect(fk.EventPhaseStart, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhumie.name) and player.phase == Player.Start and
      table.find(player.room:getOtherPlayers(player, false), function(p) return not p:isNude() end)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

zhumie:addEffect(fk.DamageInflicted, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhumie.name) and
      table.find(player.room:getOtherPlayers(player, false), function(p) return not p:isNude() end)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- “诛”：受到伤害时移去全部“诛”，每个令伤害 +1；到其下个回合开始时清除。标记效果不依赖技能拥有者仍在场
zhumie:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj225__zhumie_zhu") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = player:getMark("@tj225__zhumie_zhu")
    player.room:setPlayerMark(player, "@tj225__zhumie_zhu", 0)
    data:changeDamage(n)
  end,
})

zhumie:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@tj225__zhumie_zhu") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj225__zhumie_zhu", 0)
  end,
})

-- 发动者：选牌最多的敌人（装备多的更好，可能直接拿走）
zhumie:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = #p:getCardIds("he") + #p:getCardIds("e")
      if ai:isEnemy(p) and v > best_v then best, best_v = p, v end
    end
    return best and { best } or {}, 1
  end,
})
-- 被选者：装备少于 X+1 张就交出装备，否则弃牌拿“诛”
zhumie:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local give = table.find(choices, function(c) return c:startsWith("tj225__zhumie_give") end)
    local discard = table.find(choices, function(c) return c:startsWith("tj225__zhumie_discard") end)
    if give and discard then
      local x = tonumber(discard:split(":")[4]) or 1
      if #ai.player:getCardIds("e") < x + 1 then return { give }, 1 end
    end
    return { discard or give or choices[1] }, 1
  end,
})

return zhumie
