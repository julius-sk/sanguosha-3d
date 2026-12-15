-- General: tj055__mengda (孟达)  Skill: tj055__goude (苟得)
-- adapted from ol/pkg/xinghe/skills/goude.lua (GPL-3.0)
local tj055__goude = fk.CreateSkill{
  name = "tj055__goude",
}

Fk:loadTranslationTable{
  ["tj055__goude"] = "苟得",
  [":tj055__goude"] = "首轮开始或你登场时，你可以选择势力为魏或蜀。每回合结束时,若与你势力相同的角色此回合执行过以下项,你可以执行另一项:1.摸一张牌;2.弃置一名角色一张手牌;3.视为使用一张【杀】;4.变更势力。",

  ["#tj055__goude-change"] = "苟得：选择要变更为的势力",
  ["#tj055__goude-kingdom"] = "苟得：你可以将势力变更为魏或蜀",
  ["#tj055__goude-choice"] = "苟得：你可以选择执行一项",
  ["goude2"] = "弃置一名角色一张手牌",
  ["goude3"] = "视为使用一张【杀】",
  ["goude4"] = "变更势力",
  ["#tj055__goude-choose"] = "苟得：选择一名角色，弃置其一张手牌",
  ["#tj055__goude-slash"] = "苟得：视为使用一张【杀】",

}

tj055__goude:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj055__goude.name) then
      local room = player.room
      for _, p in ipairs(room.alive_players) do
        if p.kingdom == player.kingdom then
          local events = room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
            for _, move in ipairs(e.data) do
              if move.to == p and move.moveReason == fk.ReasonDraw and #move.moveInfo == 1 then
                return true
              elseif move.moveReason == fk.ReasonDiscard and move.proposer == p and #move.moveInfo == 1 then
                for _, info in ipairs(move.moveInfo) do
                  if info.fromArea == Card.PlayerHand then
                    return true
                  end
                end
              end
            end
          end, Player.HistoryTurn)
          if #events > 0 then return true end
          events = room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
            local use = e.data
            return use.from == p and use.card.trueName == "slash" and #Card:getIdList(use.card) == 0
          end, Player.HistoryTurn)
          if #events > 0 then return true end
          events = room.logic:getEventsOfScope(GameEvent.ChangeProperty, 1, function(e)
            local dat = e.data
            return dat.from == p and dat.results and dat.results["kingdomChange"]
          end, Player.HistoryTurn)
          if #events > 0 then return true end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {"draw1", "goude2", "goude3", "goude4", "Cancel"}
    if table.every(room.alive_players, function(p)
      return p:isKongcheng()
    end) then
      table.removeOne(choices, "goude2")
    end
    for _, p in ipairs(room.alive_players) do
      if p.kingdom == player.kingdom then
        local events
        if table.contains(choices, "draw1") then
          events = room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
            for _, move in ipairs(e.data) do
              if move.to == p and move.moveReason == fk.ReasonDraw and #move.moveInfo == 1 then
                return true
              end
            end
          end, Player.HistoryTurn)
          if #events > 0 then
            table.removeOne(choices, "draw1")
          end
        end
        if table.contains(choices, "goude2") then
          events = room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
            for _, move in ipairs(e.data) do
              if move.moveReason == fk.ReasonDiscard and move.proposer == p and #move.moveInfo == 1 then
                for _, info in ipairs(move.moveInfo) do
                  if info.fromArea == Card.PlayerHand then
                    return true
                  end
                end
              end
            end
          end, Player.HistoryTurn)
          if #events > 0 then
            table.removeOne(choices, "goude2")
          end
        end
        if table.contains(choices, "goude3") then
          events = room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
            local use = e.data
            return use.from == p and use.card.trueName == "slash" and #Card:getIdList(use.card) == 0
          end, Player.HistoryTurn)
          if #events > 0 then
            table.removeOne(choices, "goude3")
          end
        end
        if table.contains(choices, "goude4") then
          events = room.logic:getEventsOfScope(GameEvent.ChangeProperty, 1, function(e)
            local dat = e.data
            return dat.from == p and dat.results and dat.results["kingdomChange"]
          end, Player.HistoryTurn)
          if #events > 0 then
            table.removeOne(choices, "goude4")
          end
        end
      end
    end
    if #choices == 1 then return end
    local choice = room:askToChoice(player, {
        choices = choices,
        skill_name = tj055__goude.name,
        prompt = "#tj055__goude-choice",
        all_choices = {"draw1", "goude2", "goude3", "goude4", "Cancel"},
      })
    if choice == "draw1" or choice == "goude4" then
      event:setCostData(self, {choice = choice})
      return true
    elseif choice == "goude2" then
      local targets = table.filter(room.alive_players, function(p)
        return not p:isKongcheng()
      end)
      if not table.find(player:getCardIds("h"), function (id)
        return not player:prohibitDiscard(id)
      end) then
        table.removeOne(targets, player)
      end
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = tj055__goude.name,
        prompt = "#tj055__goude-choose",
        cancelable = true,
      })
      if #to > 0 then
        event:setCostData(self, {tos = to, choice = choice})
        return true
      end
    elseif choice == "goude3" then
      local use = room:askToUseVirtualCard(player, {
        name = "slash",
        skill_name = tj055__goude.name,
        prompt = "#tj055__goude-slash",
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
        skip = true,
      })
      if use then
        event:setCostData(self, {choice = choice, extra_data = use})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "draw1" then
      player:drawCards(1, tj055__goude.name)
    elseif choice == "goude2" then
      local to = event:getCostData(self).tos[1]
      if to == player then
        room:askToDiscard(player, {
          min_num = 1,
          max_num = 1,
          include_equip = false,
          skill_name = tj055__goude.name,
          cancelable = false,
        })
      else
        local id = room:askToChooseCard(player, {
          target = to,
          flag = "h",
          skill_name = tj055__goude.name,
        })
        room:throwCard(id, tj055__goude.name, to, player)
      end
    elseif choice == "goude3" then
      room:useCard(event:getCostData(self).extra_data)
    elseif choice == "goude4" then
      local allKingdoms = {"wei", "shu", "wu", "qun", "jin"}
      local exceptedKingdoms = { player.kingdom }
      for _, kingdom in ipairs(exceptedKingdoms) do
        table.removeOne(allKingdoms, kingdom)
      end
      local kingdom = room:askToChoice(player, {
        choices = allKingdoms,
        skill_name = tj055__goude.name, -- fix 2026-12-14：用本技能名，AI 才能接管
        prompt = "#tj055__goude-change",
      })
      room:changeKingdom(player, kingdom, true)
    end
  end,
})

-- "at the start of the first round or when you enter play, you may choose kingdom wei or shu"
local kingdomSpec = {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if event == fk.EventAcquireSkill then
      if target ~= player or data.skill.name ~= tj055__goude.name then return false end
      if not player.room:getBanner("RoundCount") then return false end
    end
    return player:hasSkill(tj055__goude.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    for _, k in ipairs({"wei", "shu"}) do
      if player.kingdom ~= k then table.insert(choices, k) end
    end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj055__goude.name,
      prompt = "#tj055__goude-kingdom",
    })
    if choice == nil or choice == "" or choice == "Cancel" then return false end
    event:setCostData(self, {choice = choice})
    return true
  end,
  on_use = function(self, event, target, player, data)
    player.room:changeKingdom(player, event:getCostData(self).choice, true)
  end,
}
tj055__goude:addEffect(fk.GameStart, kingdomSpec)
tj055__goude:addEffect(fk.EventAcquireSkill, kingdomSpec)

-- AI：选势力时选场上同势力角色更多的那个（不比现在多就不变）；回合结束时按「视为杀（有可杀的敌人）> 摸一张 >
-- 弃敌人一张手牌」挑，不主动变更势力。视为【杀】/弃牌目标挑收益最高的敌人。
tj055__goude:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    if ai.data[6] == "#tj055__goude-kingdom" then
      local function count(k)
        return #table.filter(ai.room.alive_players, function(p) return p ~= player and p.kingdom == k end)
      end
      local best, best_n = "Cancel", count(player.kingdom)
      for _, c in ipairs(choices) do
        if c ~= "Cancel" and count(c) > best_n then best, best_n = c, count(c) end
      end
      return { best }, 1
    end
    if ai.data[6] == "#tj055__goude-change" then
      -- 变更势力（必须换）：选能和最多队友同势力的那个
      local best, best_n = choices[1], -1
      for _, c in ipairs(choices) do
        local n = #table.filter(ai.room.alive_players, function(p)
          return p ~= player and p.kingdom == c and ai:isFriend(p)
        end)
        if n > best_n then best, best_n = c, n end
      end
      return { best }, 1
    end
    local slash = Fk:cloneCard("slash")
    local canSlash = table.find(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isEnemy(p) and player:canUseTo(slash, p, { bypass_times = true })
    end)
    if canSlash and table.contains(choices, "goude3") then return { "goude3" }, 1 end
    if table.contains(choices, "draw1") then return { "draw1" }, 1 end
    if table.contains(choices, "goude2") and table.find(ai.room.alive_players, function(p)
      return ai:isEnemy(p) and not p:isKongcheng()
    end) then
      return { "goude2" }, 1
    end
    return { "Cancel" }, 0
  end,
})

tj055__goude:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then return { p }, 1 end
    end
    return {}, 0
  end,
})

tj055__goude:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local card = Fk:cloneCard("slash")
    card.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = card }
      end)
      if v > best_val then best, best_val = p, v end
    end
    if best then return { {}, { best } }, best_val end
  end,
})

return tj055__goude
