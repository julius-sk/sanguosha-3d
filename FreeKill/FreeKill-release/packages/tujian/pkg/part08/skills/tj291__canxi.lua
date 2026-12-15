-- General: 星袁术 (tj291__xingyuanshu) / Skill: 残玺 (tj291__canxi)
-- adapted from tenyear/pkg/tenyear_star/skills/canxi.lua (FreeKill community package, GPL-3.0)
local tj291__canxi = fk.CreateSkill {
  name = "tj291__canxi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj291__canxi"] = "残玺",
  [":tj291__canxi"] = "锁定技，游戏开始时，你获得场上各势力的“玺角”标记（每少一个“玺角”便加1点体力上限）。每轮开始时，你选择一个“玺角”并选择一个效果生效直到下轮开始。1.妄生：与生效“玺角”势力相同的角色每回合首次造成的伤害或回复的体力+1；计算与其他角色的距离-1。2.向死：与生效“玺角”势力相同的其他角色每回合首次回复体力后，失去1点体力；每回合对你使用的第一张牌无效；手牌上限-1。",

  ["@canxi1-round"] = "妄生",
  ["@canxi2-round"] = "向死",
  ["@tj291__canxi_exist_kingdoms"] = "",
  ["#tj291__canxi-choice1"] = "残玺：选择本轮生效的“玺角”势力",
  ["canxi1"] = "妄生（首次伤害/回复+1，距离-1）",
  ["canxi2"] = "向死（回复后失去体力，对你用牌无效，手牌上限-1）",
  ["#tj291__canxi-choice2"] = "残玺：选择本轮对%arg势力角色生效的效果",

}

tj291__canxi:addEffect(fk.GameStart, {
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj291__canxi.name)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local kingdoms = {}
    for _, p in ipairs(room.alive_players) do
      table.insertIfNeed(kingdoms, p.kingdom)
    end
    room:setPlayerMark(player, "@tj291__canxi_exist_kingdoms", kingdoms)
    local n = #table.filter({ "wei", "shu", "wu", "qun" }, function(s)
      return not table.contains(kingdoms, s)
    end)
    if n > 0 then
      room:changeMaxHp(player, n)
    end
  end,
})

tj291__canxi:addEffect(fk.RoundStart, {
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj291__canxi.name) and #player:getTableMark("@tj291__canxi_exist_kingdoms") > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice1 = room:askToChoice(player, {
      choices = player:getMark("@tj291__canxi_exist_kingdoms"),
      skill_name = tj291__canxi.name,
      prompt = "#tj291__canxi-choice1",
    })
    local choice2 = room:askToChoice(player, {
      choices = { "canxi1", "canxi2" },
      skill_name = tj291__canxi.name,
      prompt = "#tj291__canxi-choice2:::"..choice1,
    })
    room:setPlayerMark(player, "@"..choice2.."-round", choice1)
  end,
})

tj291__canxi:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj291__canxi.name) and
      target and player:getMark("@canxi1-round") == target.kingdom and
      not table.contains(player:getTableMark(self.name .. "-turn"), target.id)
  end,
  on_cost = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, self.name .. "-turn", target.id)
    return true
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(1)
  end,
})

tj291__canxi:addEffect(fk.HpRecover, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj291__canxi.name) and
      player:getMark("@canxi2-round") == target.kingdom and
      not target.dead and target ~= player and
      not table.contains(player:getTableMark(self.name .. "-turn"), target.id)
  end,
  on_cost = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, self.name .. "-turn", target.id)
    return true
  end,
  on_use = function (self, event, target, player, data)
    player.room:loseHp(target, 1, tj291__canxi.name)
  end,
})

tj291__canxi:addEffect(fk.CardUsing, {
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj291__canxi.name) and
      target ~= player and player:getMark("@canxi2-round") == target.kingdom and
      table.contains(data.tos, player) and
      not table.contains(player:getTableMark(self.name .. "-turn"), target.id)
  end,
  on_cost = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, self.name .. "-turn", target.id)
    return true
  end,
  on_use = function (self, event, target, player, data)
    data:setNullified(player)
  end,
})

-- 妄生：该势力角色每回合首次回复的体力 +1（图鉴版新增；与首次伤害 +1 分开计）
tj291__canxi:addEffect(fk.PreHpRecover, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj291__canxi.name) and
      player:getMark("@canxi1-round") == target.kingdom and
      not table.contains(player:getTableMark("tj291__canxi_rec-turn"), target.id)
  end,
  on_cost = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "tj291__canxi_rec-turn", target.id)
    return true
  end,
  on_use = function (self, event, target, player, data)
    data:changeRecover(1)
  end,
})

-- 向死：该势力其他角色手牌上限 -1（图鉴版新增）
tj291__canxi:addEffect("maxcards", {
  correct_func = function(self, player)
    return -#table.filter(Fk:currentRoom().alive_players, function (p)
      return p ~= player and p:hasSkill(tj291__canxi.name) and p:getMark("@canxi2-round") == player.kingdom
    end)
  end,
})

tj291__canxi:addEffect("distance", {
  correct_func = function(self, from, to)
    return -#table.filter(Fk:currentRoom().alive_players, function (p)
      return p:hasSkill(tj291__canxi.name) and p:getMark("@canxi1-round") == from.kingdom
    end)
  end,
})

tj291__canxi:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "@tj291__canxi_exist_kingdoms", 0)
  room:setPlayerMark(player, "@canxi1-round", 0)
  room:setPlayerMark(player, "@canxi2-round", 0)
end)

-- AI：在“妄生（己方多的势力）”与“向死（敌方多的其他角色势力）”里挑净人数最大的组合
local function canxiCount(ai, k)
  local f, e, fo = 0, 0, 0
  for _, q in ipairs(ai.room.alive_players) do
    if q.kingdom == k then
      if ai:isFriend(q) then
        f = f + 1
        if q ~= ai.player then fo = fo + 1 end
      else
        e = e + 1
      end
    end
  end
  return f - e, e - fo
end
tj291__canxi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local prompt = ai.data[6] or ""
    if prompt:startsWith("#tj291__canxi-choice2") then
      local a, b = canxiCount(ai, prompt:split(":")[4] or "")
      return { a > b and "canxi1" or "canxi2" }, 1
    end
    local best, best_v = choices[1], -99
    for _, k in ipairs(choices) do
      local a, b = canxiCount(ai, k)
      if math.max(a, b) > best_v then best, best_v = k, math.max(a, b) end
    end
    return { best }, 1
  end,
})

return tj291__canxi
