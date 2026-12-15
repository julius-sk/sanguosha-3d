-- General: 孙寒华 (tj251__sunhanhua) / Skill: 冲虚 (tj251__chongxu)
-- original
local chongxu = fk.CreateSkill {
  name = "tj251__chongxu",
}

Fk:loadTranslationTable{
  ["tj251__chongxu"] = "冲虚",
  [":tj251__chongxu"] = "每轮限一次，当有角色的体力值发生变化的结算完成后，你可以弃置字数和为9的牌，然后按喜欢的顺序执行下面四项：1.弃置场上一张牌，2.弃置一名角色的一张手牌，3.对一名角色造成一点伤害，4.令一名角色的一个技能本回合失效。",

  ["tj251__chongxu_active"] = "冲虚",
  ["#tj251__chongxu-invoke"] = "冲虚：你可以弃置牌名字数之和为9的牌，然后依次执行四项效果",
  ["#tj251__chongxu-order"] = "冲虚：选择下一项要执行的效果",
  ["tj251__chongxu1"] = "弃置场上一张牌",
  ["tj251__chongxu2"] = "弃置一名角色的一张手牌",
  ["tj251__chongxu3"] = "对一名角色造成1点伤害",
  ["tj251__chongxu4"] = "令一名角色的一个技能本回合失效",
  ["#tj251__chongxu1-choose"] = "冲虚：弃置场上一张牌",
  ["#tj251__chongxu2-choose"] = "冲虚：弃置一名角色的一张手牌",
  ["#tj251__chongxu3-choose"] = "冲虚：对一名角色造成1点伤害",
  ["#tj251__chongxu4-choose"] = "冲虚：令一名角色的一个技能本回合失效",
  ["#tj251__chongxu4-skill"] = "冲虚：选择 %dest 的一个技能，令其本回合失效",
  ["#tj251__chongxu_log"] = "%from 令 %to 的技能 %arg 本回合失效",
}

chongxu:addAuxActiveSkill("tj251__chongxu_active", {
  target_num = 0,
  min_card_num = 1,
  card_filter = function(self, player, to_select, selected)
    if player:prohibitDiscard(to_select) then return false end
    local n = Fk:getCardById(to_select):getNameLength()
    for _, id in ipairs(selected) do
      n = n + Fk:getCardById(id):getNameLength()
    end
    return n <= 9
  end,
  feasible = function(self, player, selected, selected_cards)
    local n = 0
    for _, id in ipairs(selected_cards) do
      n = n + Fk:getCardById(id):getNameLength()
    end
    return n == 9
  end,
})

chongxu:addEffect(fk.HpChanged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chongxu.name) and not player:isNude() and
      player:usedSkillTimes(chongxu.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = "tj251__chongxu_active",
      prompt = "#tj251__chongxu-invoke",
      cancelable = true,
    })
    if success and dat and #dat.cards > 0 then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, chongxu.name, player, player)
    local all_choices = { "tj251__chongxu1", "tj251__chongxu2", "tj251__chongxu3", "tj251__chongxu4" }
    local choices = table.simpleClone(all_choices)
    while #choices > 0 and not player.dead do
      local choice = choices[1]
      if #choices > 1 then
        choice = room:askToChoice(player, {
          choices = choices,
          all_choices = all_choices,
          skill_name = chongxu.name,
          prompt = "#tj251__chongxu-order",
        })
        if not table.contains(choices, choice) then
          choice = choices[1]
        end
      end
      table.removeOne(choices, choice)
      if choice == "tj251__chongxu1" then
        local targets = table.filter(room.alive_players, function (p)
          return #p:getCardIds("ej") > 0
        end)
        if #targets > 0 then
          local to = room:askToChoosePlayers(player, {
            targets = targets,
            min_num = 1,
            max_num = 1,
            prompt = "#tj251__chongxu1-choose",
            skill_name = chongxu.name,
            cancelable = false,
          })[1] or targets[1]
          local flag = "ej"
          local id = room:askToChooseCard(player, {
            target = to,
            flag = flag,
            skill_name = chongxu.name,
          })
          if id then
            room:throwCard(id, chongxu.name, to, player)
          end
        end
      elseif choice == "tj251__chongxu2" then
        local targets = table.filter(room.alive_players, function (p)
          return not p:isKongcheng()
        end)
        if #targets > 0 then
          local to = room:askToChoosePlayers(player, {
            targets = targets,
            min_num = 1,
            max_num = 1,
            prompt = "#tj251__chongxu2-choose",
            skill_name = chongxu.name,
            cancelable = false,
          })[1] or targets[1]
          if to == player then
            room:askToDiscard(player, {
              min_num = 1,
              max_num = 1,
              include_equip = false,
              skill_name = chongxu.name,
              cancelable = false,
            })
          else
            local id = room:askToChooseCard(player, {
              target = to,
              flag = "h",
              skill_name = chongxu.name,
            })
            if id then
              room:throwCard(id, chongxu.name, to, player)
            end
          end
        end
      elseif choice == "tj251__chongxu3" then
        local to = room:askToChoosePlayers(player, {
          targets = room.alive_players,
          min_num = 1,
          max_num = 1,
          prompt = "#tj251__chongxu3-choose",
          skill_name = chongxu.name,
          cancelable = false,
        })[1] or room.alive_players[1]
        if to then
          room:damage{
            from = player,
            to = to,
            damage = 1,
            skillName = chongxu.name,
          }
        end
      elseif choice == "tj251__chongxu4" then
        local targets = table.filter(room.alive_players, function (p)
          return table.find(p:getSkillNameList(), function (s)
            return Fk.skills[s] and Fk.skills[s]:isPlayerSkill(p)
          end) ~= nil
        end)
        if #targets > 0 then
          local to = room:askToChoosePlayers(player, {
            targets = targets,
            min_num = 1,
            max_num = 1,
            prompt = "#tj251__chongxu4-choose",
            skill_name = chongxu.name,
            cancelable = false,
          })[1] or targets[1]
          local skills = table.filter(to:getSkillNameList(), function (s)
            return Fk.skills[s] and Fk.skills[s]:isPlayerSkill(to)
          end)
          local s = room:askToChoice(player, {
            choices = skills,
            skill_name = chongxu.name,
            prompt = "#tj251__chongxu4-skill::"..to.id,
            detailed = true,
          })
          if not table.contains(skills, s) then
            s = skills[1]
          end
          room:invalidateSkill(to, s, "-turn", chongxu.name)
          room:sendLog{
            type = "#tj251__chongxu_log",
            from = player.id,
            to = { to.id },
            arg = s,
            toast = true,
          }
        end
      end
    end
  end,
})

-- AI: 找牌名字数和为 9、张数最少（≤3，手牌多时 ≤4）且最不值钱的一组牌发动；
-- 顺序：先封技能，再拆场上、弃手牌，最后伤害；都针对敌人（拆场上优先拆队友判定区）
local function chongxuEnemy(ai, targets)
  local pick
  for _, p in ipairs(targets) do
    if ai:isEnemy(p) and (not pick or p.hp < pick.hp) then pick = p end
  end
  return pick
end
chongxu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "tj251__chongxu_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    if not table.find(ai.room.alive_players, function(p) return ai:isEnemy(p) end) then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    ai:sortCards(cards, "keep_value")
    cards = table.slice(cards, 1, math.min(#cards, 10) + 1)
    local limit = #ai.player:getCardIds("he") >= 6 and 4 or 3
    local best, best_cost
    local function dfs(start, chosen, sum, cost)
      if sum == 9 then
        if not best or #chosen < #best or (#chosen == #best and cost < best_cost) then
          best, best_cost = table.simpleClone(chosen), cost
        end
        return
      end
      if #chosen >= limit then return end
      for i = start, #cards do
        local len = Fk:getCardById(cards[i]):getNameLength()
        if sum + len <= 9 then
          table.insert(chosen, cards[i])
          dfs(i + 1, chosen, sum + len, cost + ai:getCardValue(cards[i], "keep_value") + 1)
          table.remove(chosen)
        end
      end
    end
    dfs(1, {}, 0, 0)
    if best then return { best, {} }, 1 end
  end,
})
chongxu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    for _, c in ipairs({ "tj251__chongxu4", "tj251__chongxu1", "tj251__chongxu2", "tj251__chongxu3" }) do
      if table.contains(choices, c) then return { c }, 1 end
    end
    return { choices[1] }, 0 -- 选技能：第一个
  end,
})
chongxu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    local targets = ai:getEnabledTargets()
    local pick
    if prompt:startsWith("#tj251__chongxu1") then
      for _, p in ipairs(targets) do
        if ai:isFriend(p) and #p:getCardIds("j") > 0 and #p:getCardIds("e") == 0 then pick = p break end
      end
      pick = pick or table.find(targets, function(p) return ai:isEnemy(p) and #p:getCardIds("e") > 0 end)
      pick = pick or table.find(targets, function(p) return ai:isFriend(p) and #p:getCardIds("j") > 0 end)
      pick = pick or table.find(targets, function(p) return ai:isEnemy(p) end)
    elseif prompt:startsWith("#tj251__chongxu2") then
      pick = table.find(targets, function(p) return ai:isEnemy(p) end)
    else
      pick = chongxuEnemy(ai, targets)
    end
    pick = pick or table.find(targets, function(p) return p == ai.player end) or targets[1]
    return { pick }, 1
  end,
})

return chongxu
