-- General: tj299__mouliubiao (谋刘表)  Skill: 自守
-- adapted from tenyear/pkg/tenyear_ex/skills/zishou.lua and ol/pkg/ol_exyj/skills/zishou.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：不防止伤害；改为结束阶段弃置「本回合对其他角色造成伤害的次数」张牌。
-- 「若如此做」管到整句：只有摸牌阶段多摸了牌，结束阶段的两段效果才生效。

local zishou = fk.CreateSkill {
  name = "tj299__zishou",
}

Fk:loadTranslationTable{
  ["tj299__zishou"] = "自守",
  [":tj299__zishou"] = "摸牌阶段，你可以多摸X张牌（X为势力数）。若如此做，结束阶段，你弃置本回合你对其他角色造成伤害次数张牌，若你本回合未使用牌指定过其他角色为目标，你可以弃置任意张花色各不同的手牌，然后摸等量的牌。",

  ["#tj299__zishou-draw"] = "自守：你可以多摸%arg张牌",
  ["#tj299__zishou-discard"] = "自守：你可以弃置任意张花色各不相同的手牌，摸等量的牌",
  ["tj299__zishou_active"] = "自守",
}

zishou:addAuxActiveSkill("tj299__zishou_active", {
  min_card_num = 1,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    if table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select) and
      Fk:getCardById(to_select).suit ~= Card.NoSuit then
      if #selected == 0 then
        return true
      else
        return table.every(selected, function(id)
          return Fk:getCardById(to_select):compareSuitWith(Fk:getCardById(id), true)
        end)
      end
    end
  end,
})

zishou:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zishou.name) and player.phase == Player.Draw
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local kingdoms = {}
    for _, p in ipairs(room.alive_players) do
      table.insertIfNeed(kingdoms, p.kingdom)
    end
    local num = #kingdoms
    if room:askToSkillInvoke(player, {
      skill_name = zishou.name,
      prompt = "#tj299__zishou-draw:::" .. num,
    }) then
      event:setCostData(self, { choice = num })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + event:getCostData(self).choice
  end,
})

zishou:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Finish and
      player:usedSkillTimes(zishou.name, Player.HistoryTurn) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- 弃置本回合对其他角色造成伤害次数张牌（强制）
    local n = #room.logic:getActualDamageEvents(999, function(e)
      return e.data.from == player and e.data.to ~= player
    end, Player.HistoryTurn)
    if n > 0 and not player:isNude() then
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = zishou.name,
        cancelable = false,
      })
    end
    if player.dead or player:isKongcheng() then return end
    if #room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local use = e.data
      return use.from == player and table.find(use.tos, function(p) return p ~= player end) ~= nil
    end, Player.HistoryTurn) > 0 then return end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj299__zishou_active",
      prompt = "#tj299__zishou-discard",
      cancelable = true,
    })
    if success and dat then
      room:throwCard(dat.cards, zishou.name, player, player)
      if not player.dead then
        player:drawCards(#dat.cards, zishou.name)
      end
    end
  end,
})

-- AI：多摸势力数张牌总是划算（结束阶段只按造成伤害的次数弃牌）。
--     结束阶段的“弃花色各不同的手牌再摸等量”：每种花色挑一张不值钱的（keep_value < 3.5，不换杀闪桃酒等）。
zishou:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
zishou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "tj299__zishou_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return ai:getCardValue(id, "keep_value") < 3.5
    end)
    ai:sortCards(cards, "keep_value")
    local pick, suits = {}, {}
    for _, id in ipairs(cards) do
      local suit = Fk:getCardById(id).suit
      if not suits[suit] then
        suits[suit] = true
        table.insert(pick, id)
      end
    end
    if #pick == 0 then return nil end
    return { pick, {} }, #pick * 10
  end,
})

return zishou
