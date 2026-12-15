-- General: 赵昂 (tj068__zhaoang)
-- Skill: 夙守 (tj068__sushou)
-- adapted from tenyear/pkg/tenyear_huicui/skills/sushou.lua (GPL-3.0)
local tj068__sushou = fk.CreateSkill {
  name = "tj068__sushou",
}

Fk:loadTranslationTable{
  ["tj068__sushou"] = "夙守",
  [":tj068__sushou"] = "一名角色的出牌阶段开始时，若其手牌数是全场唯一最多的，你可以失去1点体力，摸X张牌（X为你已损失的体力值）。若该角色不为你，你观看其一半数量的手牌（向上取整），且可以用至多X张手牌替换其中等量的牌。",

  ["#tj068__sushou-invoke"] = "夙守：你可以失去1点体力并摸牌，与 %dest 交换手牌",
  ["#tj068__sushou-exchange"] = "夙守：与 %dest 交换至多%arg张手牌",
}

Fk:addPoxiMethod{
  name = tj068__sushou.name,
  prompt = function (data, extra_data)
    return "#tj068__sushou-exchange::" .. extra_data.target .. ":" .. Self:getLostHp()
  end,
  card_filter = function(to_select, selected, data, extra_data)
    return #selected / 2 <= Self:getLostHp()
  end,
  feasible = function (selected, data, extra_data)
    if #selected % 2 == 0 then
      local n = 0
      for _, id in ipairs(selected) do
        if table.contains(data[1][2], id) then
          n = n + 1
        end
      end
      return n == #selected / 2
    end
  end,
}

tj068__sushou:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj068__sushou.name) and target.phase == Player.Play and
      player.hp > 0 and not target.dead and
      table.every(player.room.alive_players, function (p)
        return p == target or p:getHandcardNum() < target:getHandcardNum()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj068__sushou.name,
      prompt = "#tj068__sushou-invoke::" .. target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:loseHp(player, 1, tj068__sushou.name)
    if player.dead then return end
    local x = player:getLostHp()
    if x > 0 then
      player:drawCards(x, tj068__sushou.name)
    end
    if target == player or target.dead or target:isKongcheng() then return end
    local cards = room:tableRandomPick(target:getCardIds("h"), (target:getHandcardNum() + 1) // 2)
    local results = room:askToPoxi(player, {
      poxi_type = tj068__sushou.name,
      data = {
        { target:toLogString(), cards },
        { player:toLogString(), player:getCardIds("h") },
      },
      extra_data = {
        target = target.id,
      },
      cancelable = true,
    })
    local cards1 = table.filter(results, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    local cards2 = table.filter(results, function (id)
      return table.contains(cards, id)
    end)
    room:swapCards(player, {
      { player, cards1 },
      { target, cards2 },
    }, tj068__sushou.name)
  end,
})

-- AI：体力≥2 时才发动（“忠节”回血已用过则要≥3）；按「失去1点体力 + 摸X张」算收益，本轮“忠节”回血还没用时（失去体力后可自救）加分，
-- 目标是敌人时（可换走其好牌）再加一点。换牌：用自己最不值钱的手牌换对方更值钱的牌，队友不换。
tj068__sushou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local player = ai.player
    if player.hp < 2 then return false end
    local x = player:getLostHp() + 1
    local v = ai:getBenefitOfEvents(function(logic)
      logic:loseHp(player, 1, self.skill_name)
      logic:drawCards(player, x, self.skill_name)
    end)
    if player:hasSkill("tj068__zhongjie") and player:getMark("tj068__zhongjie_recover-round") == 0 then
      v = v + 200
    elseif player.hp < 3 then
      return false
    end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    if to and to ~= player and ai:isEnemy(to) then v = v + 30 end
    return v > 0
  end,
})
tj068__sushou:addAI(Fk.Ltk.AI.newPoxiStrategy {
  think = function(self, ai)
    local data = ai.data.data
    local to = ai.room:getPlayerById(ai.data.extra_data.target)
    if not to or ai:isFriend(to) then return {}, 0 end
    local theirs, mine = table.simpleClone(data[1][2]), table.simpleClone(data[2][2])
    ai:sortCards(theirs, "keep_value", true)
    ai:sortCards(mine, "keep_value")
    local ret = {}
    for i = 1, math.min(ai.player:getLostHp(), #theirs, #mine) do
      if ai:getCardValue(theirs[i], "keep_value") <= ai:getCardValue(mine[i], "keep_value") then break end
      table.insert(ret, theirs[i])
      table.insert(ret, mine[i])
    end
    return ret, 1
  end,
})

return tj068__sushou
