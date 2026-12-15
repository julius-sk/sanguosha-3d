-- General: 谋苏飞 (tj247__mousufei) / Skill: 数荐
-- original
local shujian = fk.CreateSkill {
  name = "tj247__shujian",
}

Fk:loadTranslationTable{
  ["tj247__shujian"] = "数荐",
  [":tj247__shujian"] = "出牌阶段限三次，你可以交给一名其他角色一张牌，令其选择一项：1.令你摸3-X张牌并弃置2-X张牌；2.令你或其视为使用3-X张【过河拆桥】且你本回合不能再发动此技能。（X为本阶段此前发动此技能的次数）",
  ["#tj247__shujian"] = "数荐：交给一名其他角色一张牌，令其选择一项",
  ["#tj247__shujian-choice"] = "数荐：请为 %src 选择一项",
  ["tj247__shujian_draw"] = "令%src摸%arg张牌并弃置%arg2张牌",
  ["tj247__shujian_src"] = "令%src视为使用%arg张【过河拆桥】，其本回合不能再发动“数荐”",
  ["tj247__shujian_self"] = "你视为使用%arg张【过河拆桥】，%src本回合不能再发动“数荐”",
  ["#tj247__shujian-discard"] = "数荐：请弃置%arg张牌",
  ["#tj247__shujian-use"] = "数荐：视为使用【过河拆桥】（第%arg张，共%arg2张）",
}

shujian:addEffect("active", {
  anim_type = "control",
  prompt = "#tj247__shujian",
  max_phase_use_time = 3,
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(shujian.name, Player.HistoryPhase) < 3 and
      player:getMark("tj247__shujian_ban-turn") == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    -- X: times used earlier in this phase (the current use is already counted)
    local x = math.max(0, player:usedSkillTimes(shujian.name, Player.HistoryPhase) - 1)
    room:obtainCard(target, effect.cards, false, fk.ReasonGive, player, shujian.name)
    if player.dead or target.dead then return end
    local n = 3 - x
    local choices = {
      "tj247__shujian_draw:" .. player.id .. "::" .. n .. ":" .. math.max(0, 2 - x),
      "tj247__shujian_src:" .. player.id .. "::" .. n,
      "tj247__shujian_self:" .. player.id .. "::" .. n,
    }
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = shujian.name,
      prompt = "#tj247__shujian-choice:" .. player.id,
    })
    if choice == nil or choice == "" then choice = choices[1] end
    if choice:startsWith("tj247__shujian_draw") then
      player:drawCards(n, shujian.name)
      local m = 2 - x
      if m > 0 and not player.dead and not player:isNude() then
        room:askToDiscard(player, {
          min_num = m,
          max_num = m,
          include_equip = true,
          skill_name = shujian.name,
          prompt = "#tj247__shujian-discard:::" .. m,
          cancelable = false,
        })
      end
    else
      local user = choice:startsWith("tj247__shujian_src") and player or target
      room:setPlayerMark(player, "tj247__shujian_ban-turn", 1)
      for i = 1, n do
        if user.dead then break end
        local use = room:askToUseVirtualCard(user, {
          name = "dismantlement",
          skill_name = shujian.name,
          prompt = "#tj247__shujian-use:::" .. i .. ":" .. n,
          cancelable = false,
        })
        if not use then break end
      end
    end
  end,
})

-- 出牌：把最不值钱的牌交给手牌最少的友方（友方会选自己用【过河拆桥】拆敌人）
shujian:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 7,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "virtual_viewas" then -- 视为使用【过河拆桥】（不能取消）：挑收益最高的目标
      local card = Fk:cloneCard("dismantlement")
      card.skillName = self.skill_name
      local best, best_val = nil, -100000
      for _, p in ipairs(ai:getEnabledTargets()) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = p, v end
      end
      if best then return { {}, { best } }, 1 end
      return nil
    end
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    if not table.find(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isEnemy(p) and not p:isAllNude()
    end) then return nil, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil, 0 end
    ai:sortCards(cards, "keep_value")
    local best
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then return nil, 0 end
    return { { cards[1] }, { best } }, 100
  end,
})
-- 被交牌者：自己用【过河拆桥】拆敌人；敌人都没牌可拆时（拆桥不能取消）改选“摸牌弃牌”
shujian:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local selfUse = table.find(choices, function(c) return c:startsWith("tj247__shujian_self") end)
    local draw = table.find(choices, function(c) return c:startsWith("tj247__shujian_draw") end)
    if not table.find(ai.room:getOtherPlayers(ai.player, false), function(p)
      return ai:isEnemy(p) and not p:isAllNude()
    end) then
      return { draw or choices[1] }, 1
    end
    return { selfUse or choices[1] }, 1
  end,
})

return shujian
