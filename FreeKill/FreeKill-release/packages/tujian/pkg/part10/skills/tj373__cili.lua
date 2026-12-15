-- General: 环淑君 (tj373__huanshujun) / Skill: 慈厉 (tj373__cili)
-- adapted from tenyear/pkg/tenyear_huicui/skills/cili.lua (GPL-3.0)
local tj373__cili = fk.CreateSkill{
  name = "tj373__cili",
}

Fk:loadTranslationTable{
  ["tj373__cili"] = "慈厉",
  [":tj373__cili"] = "每轮开始时，你可选择一名角色并记录其当前体力值，直到其下个回合结束时，若其于此期间内使用的牌数不小于/小于记录值，你可令其摸/随机弃置记录值张牌（至多摸或弃置五张牌）。",

  ["@tj373__cili"] = "慈厉",
  ["#tj373__cili-choose"] = "慈厉：选择一名角色，记录其体力值，其回合结束时根据使用牌数执行效果",
  ["#tj373__cili-discard"] = "慈厉：你可以令%dest弃置%arg张牌",
  ["#tj373__cili-draw"] = "慈厉：你可以令%dest摸%arg张牌",

}

tj373__cili:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj373__cili.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj373__cili-choose",
      skill_name = tj373__cili.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(to, "@tj373__cili", "0/"..to.hp)
    room:addTableMark(to, "tj373__cili_src", player)
  end,
})

tj373__cili:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tj373__cili.name) and
      table.contains(target:getTableMark("tj373__cili_src"), player)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local mark = string.split(target:getMark("@tj373__cili"), "/")
    local n1, n2 = tonumber(mark[1]), tonumber(mark[2])
    if n2 > n1 then
      if not target:isNude() and
        room:askToSkillInvoke(player, {
          skill_name = tj373__cili.name,
          prompt = "#tj373__cili-discard::"..target.id..":"..n2,
        }) then
        event:setCostData(self, { tos = { target }, choice = "discard", n = n2 })
        return true
      end
    elseif not target.dead then
      if room:askToSkillInvoke(player, {
          skill_name = tj373__cili.name,
          prompt = "#tj373__cili-draw::"..target.id..":"..n2,
        }) then
        event:setCostData(self, { tos = { target }, choice = "draw", n = n2 })
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local n = math.min(event:getCostData(self).n, 5)
    if choice == "discard" then
      room:throwCard(room:tableRandomPick(target:getCardIds("he"), n), tj373__cili.name, target, target)
    else
      target:drawCards(n, tj373__cili.name)
    end
  end,

  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@tj373__cili", 0)
    room:setPlayerMark(player, "tj373__cili_src", 0)
  end,
})

tj373__cili:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@tj373__cili") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local mark = string.split(player:getMark("@tj373__cili"), "/")
    local n1, n2 = tonumber(mark[1]), mark[2]
    n1 = n1 + 1
    room:setPlayerMark(player, "@tj373__cili", n1.."/"..n2)
  end,
})

-- AI：结算时只做有利的一边（敌方弃牌 / 友方摸牌），所以选谁都不亏，挑更可能触发有利结果的人：
-- 体力高的敌人（回合内用牌数不容易达到体力值 → 弃牌），体力低的友方（容易达到 → 摸牌）。
tj373__cili:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local n = math.min(p.hp, 5)
      local v = 0
      if ai:isEnemy(p) then
        v = n * (p.hp >= 3 and 0.7 or 0.3)
      elseif ai:isFriend(p) then
        v = n * (p.hp <= 2 and 0.7 or 0.3)
      end
      if v > best_v then best, best_v = p, v end
    end
    if not best then return {}, 0 end
    return { best }, best_v
  end,
})

tj373__cili:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2] or ""
    local id = tonumber(prompt:split(":")[3])
    local to = id and ai.room:getPlayerById(id)
    if not to then return false end
    if prompt:startsWith("#tj373__cili-discard") then return ai:isEnemy(to) end
    return ai:isFriend(to)
  end,
})

return tj373__cili
