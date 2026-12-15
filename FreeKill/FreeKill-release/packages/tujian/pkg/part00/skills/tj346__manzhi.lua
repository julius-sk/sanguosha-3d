-- General: 孟优 (tj346__mengyou)
-- Skill: 蛮智 (tj346__manzhi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/manzhi.lua (GPL-3.0)
local tj346__manzhi = fk.CreateSkill {
  name = "tj346__manzhi",
}

Fk:loadTranslationTable{
  ["tj346__manzhi"] = "蛮智",
  [":tj346__manzhi"] = "准备阶段或结束阶段，若你此时的体力值与你本回合准备阶段的体力值相同，你可以选择一名其他角色并选择本回合未选择过的一项：1.令其交给你两张牌，然后其视为使用一张无距离限制的【杀】；2.获得其区域内的至多两张牌，然后交给其等量的牌并摸一张牌。",

  ["@tj346__manzhi-turn"] = "蛮智",
  ["#tj346__manzhi-ask"] = "蛮智：你可以对一名角色发动“蛮智”，执行选项",
  ["tj346__manzhi_give"] = "令其交给你两张牌，其视为使用【杀】",
  ["tj346__manzhi_prey"] = "获得其至多两张牌，交给其等量牌",
  ["#tj346__manzhi-slash"] = "蛮智：你可以视为使用一张无距离限制的【杀】",
  ["#tj346__manzhi-give"] = "蛮智：请交给 %dest %arg张牌",
}

tj346__manzhi:addAuxActiveSkill("tj346__manzhi_active", {
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    local all_choices = {"tj346__manzhi_give", "tj346__manzhi_prey"}
    local choices = table.filter(all_choices, function (str)
      return not table.contains(player:getTableMark("_manzhi-turn"), str)
    end)
    return UI.ComboBox {choices = choices, all_choices = all_choices}
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 and to_select ~= player then
      if self.interaction.data == "tj346__manzhi_give" then
        return #to_select:getCardIds("he") > 1
      else
        return not to_select:isAllNude()
      end
    end
  end,
})

tj346__manzhi:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj346__manzhi.name) then
      if player.phase == Player.Finish then
        if player:getMark("@tj346__manzhi-turn") == 0 or player.hp ~= tonumber(player:getMark("@tj346__manzhi-turn")) then return end
        local record = player:getTableMark("_manzhi-turn")
        if #record >= 2 then return end
        return table.find(player.room:getOtherPlayers(player, false), function(p)
          return (not table.contains(record, "tj346__manzhi_give") and #p:getCardIds("he") > 1) or
            (not table.contains(record, "tj346__manzhi_prey") and #p:getCardIds("hej") > 0)
        end)
      elseif player.phase == Player.Start then
        return table.find(player.room:getOtherPlayers(player, false), function(p)
          return not p:isAllNude()
        end)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj346__manzhi_active",
      prompt = "#tj346__manzhi-ask",
      cancelable = true,
      no_indicate = false,
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.phase == Player.Start then
      room:setPlayerMark(player, "@tj346__manzhi-turn", tostring(player.hp))
    end
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    room:addTableMark(player, "_manzhi-turn", choice)
    if choice == "tj346__manzhi_give" then
      local cards = room:askToCards(to, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = tj346__manzhi.name,
        cancelable = false,
        pattern = nil,
        prompt = "#tj346__manzhi-give::"..player.id..":2",
      })
      room:moveCardTo(cards, Player.Hand, player, fk.ReasonGive, tj346__manzhi.name, nil, false, player)
      if not to.dead then
        room:askToUseVirtualCard(to, {
          name = "slash",
          skill_name = tj346__manzhi.name,
          prompt = "#tj346__manzhi-slash",
          cancelable = false,
          extra_data = {
            bypass_distances = true,
            bypass_times = true,
            extraUse = true,
          },
        })
      end
    else
      local cards = room:askToChooseCards(player, {
        skill_name = tj346__manzhi.name,
        min = 1,
        max = 2,
        target = to,
        flag = "hej",
      })
      room:moveCardTo(cards, Player.Hand, player, fk.ReasonPrey, tj346__manzhi.name, nil, false, player)
      local num = #cards
      if player.dead or player:isNude() then return end
      local give = room:askToCards(player, {
        min_num = num,
        max_num = num,
        include_equip = true,
        skill_name = tj346__manzhi.name,
        cancelable = false,
        pattern = nil,
        prompt = "#tj346__manzhi-give::"..to.id..":"..num,
      })
      room:moveCardTo(give, Player.Hand, to, fk.ReasonGive, tj346__manzhi.name, nil, false, player)
      if not player.dead then
        player:drawCards(1, tj346__manzhi.name)
      end
    end
  end,

  --已知：
  --笔伐和蛮智自选，若先选笔伐流失体力，则结束阶段蛮智可以发动
  --在准备阶段蛮智结算中受到伤害，结束阶段蛮智不能发动
  --在其他角色区域均没有牌时不会有读条，此时结束阶段如果满足条件仍能发动
  --机制不明，暂时采用双逻辑记录
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and target:hasSkill(tj346__manzhi.name) and player.phase == Player.Start and
      player:getMark("@tj346__manzhi-turn") == 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj346__manzhi-turn", tostring(player.hp))
  end
})

-- AI：优先令牌最多的敌人交两张牌（其视为出【杀】）；该项用过后，获得牌最多的敌人的牌（交回最不值钱的牌）。
--     交牌询问（双方）都交最不值钱的牌。
tj346__manzhi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] == "virtual_viewas" then -- 被选中的角色视为出【杀】：挑收益最高的目标
      local slash = Fk:cloneCard("slash")
      slash.skillName = self.skill_name
      local best, best_val = nil, -10000
      for _, p in ipairs(ai:getEnabledTargets()) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = slash }
        end)
        if v > best_val then best, best_val = p, v end
      end
      if best then return { {}, { best } }, best_val end
      return nil
    elseif ai.data[1] ~= "tj346__manzhi_active" then -- 发动过程中的其他询问（交牌）转交给它们自己的策略
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local skill = Fk.skills["tj346__manzhi_active"]
    local choices = skill:interaction(ai.player).choices or {}
    for _, choice in ipairs({ "tj346__manzhi_give", "tj346__manzhi_prey" }) do
      if table.contains(choices, choice) then
        ai.handler:update("Interaction", "1", "update", choice)
        local best, n = nil, choice == "tj346__manzhi_give" and 2 or 1
        for _, p in ipairs(ai:getEnabledTargets()) do
          local num = #p:getCardIds(choice == "tj346__manzhi_give" and "he" or "hej")
          if ai:isEnemy(p) and num >= n then best, n = p, num + 1 end
        end
        if best then return { {}, { best }, choice }, 1 end
      end
    end
  end,
})

tj346__manzhi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, data.min_num + 1), 0
  end,
})

return tj346__manzhi
