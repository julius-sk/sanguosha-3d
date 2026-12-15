-- General: tj018__moudengai (谋邓艾)  Skill: tj018__zhouxi (骤袭)
-- adapted from tenyear/tenyear_mou/skills/zhouxi.lua
local zhouxi = fk.CreateSkill {
  name = "tj018__zhouxi",
}

Fk:loadTranslationTable{
  ["tj018__zhouxi"] = "骤袭",
  [":tj018__zhouxi"] = "出牌阶段限一次，你可以弃置所有无法指定其他角色为目标的手牌，然后依次选择等量项：1.本回合与其他角色距离-X；2.视为对至多X名角色使用一张【顺手牵羊】；3.视为对至多X名角色使用一张【杀】。若你执行了所有选项，此技能视为未发动过（X为该项被选择的次序）。",

  ["#tj018__zhouxi"] = "骤袭：弃置所有当前无法指定其他角色目标的手牌",
  ["tj018__zhouxi_distance"] = "本回合与其他角色距离-%arg",
  ["tj018__zhouxi_snatch"] = "视为对至多%arg名角色使用【顺手牵羊】",
  ["tj018__zhouxi_slash"] = "视为对至多%arg名角色使用【杀】",
  ["@tj018__zhouxi-turn"] = "骤袭",
  ["#tj018__zhouxi-use"] = "骤袭：你可以视为使用【%arg】，选择%arg2名目标角色",

}

zhouxi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj018__zhouxi",
  can_use = function(self, player)
    return player:usedSkillTimes(zhouxi.name, Player.HistoryPhase) == 0 and
      table.find(player:getCardIds("h"), function(id)
        if player:prohibitDiscard(id) then return false end
        return table.every(Fk:getCardById(id):getAvailableTargets(player), function(p) return p == player end)
      end)
  end,
  target_num = 0,
  card_num = 0,
  card_filter = Util.FalseFunc,
  visible_pile = function(self, player)
    return table.filter(player:getCardIds("h"), function(id)
      if player:prohibitDiscard(id) then return false end
      return table.every(Fk:getCardById(id):getAvailableTargets(player), function(p) return p == player end)
    end)
  end,
  on_use = function(self, room, effect)
    local skillName = zhouxi.name
    local player = effect.from
    local cards = table.filter(player:getCardIds("h"), function(id)
      if player:prohibitDiscard(id) then return false end
      return table.every(Fk:getCardById(id):getAvailableTargets(player), function(p) return p == player end)
    end)
    if #cards == 0 then return end
    room:throwCard(cards, skillName, player, player)
    local choices = {"tj018__zhouxi_distance", "tj018__zhouxi_snatch", "tj018__zhouxi_slash"}
    local effects = {}
    local times = {0, 0, 0}
    for i = 1, math.min(#cards, 3), 1 do
      local _choices = {}
      local all_choices = {}
      for j = 1, 3, 1 do
        local k = times[j]
        if k == 0 then
          table.insert(_choices, choices[j] .. ":::" .. i)
          table.insert(all_choices, choices[j] .. ":::" .. i)
        else
          table.insert(all_choices, choices[j] .. ":::" .. k)
        end
      end
      local choice = room:askToChoice(player, {
        choices = _choices,
        skill_name = skillName,
        all_choices = all_choices,
      })
      if choice:startsWith("tj018__zhouxi_distance") then
        times[1] = i
        table.insert(effects, "distance")
      elseif choice:startsWith("tj018__zhouxi_snatch") then
        times[2] = i
        table.insert(effects, "snatch")
      else
        times[3] = i
        table.insert(effects, "slash")
      end
    end
    for i, choice in ipairs(effects) do
      if choice == "distance" then
        room:addPlayerMark(player, "@tj018__zhouxi-turn", i)
      else
        local card = Fk:cloneCard(choice)
        card.skillName = skillName
        local targets  = table.filter(room.alive_players, function(p)
          return player:canUseTo(card, p, { bypass_times = true })
        end)
        if #targets > 0 then
          targets = room:askToChoosePlayers(player, {
            targets = targets,
            min_num = 1,
            max_num = i,
            prompt = "#tj018__zhouxi-use:::" .. choice .. ":" .. i,
            skill_name = skillName,
            cancelable = false
          })
          room:useCard({
            from = player,
            tos = targets,
            card = card,
            extraUse = true
          })
        end
      end
      if player.dead then return end
    end
    if #effects == 3 then
      player:setSkillUseHistory(skillName, 0, Player.HistoryPhase)
    end
  end,
})

zhouxi:addEffect("distance", {
  correct_func = function(self, from, to)
    return -from:getMark("@tj018__zhouxi-turn")
  end,
})

-- AI (batch3): use when >= 2 cards would be discarded (or 1 that is not a peach); options ordered so the
-- multi-target ones get the larger X (3 cards: distance, snatch, slash -> skill resets). Targets: enemies.
local zhouxiN = {}
zhouxi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local cards = table.filter(player:getCardIds("h"), function(id)
      if player:prohibitDiscard(id) then return false end
      return table.every(Fk:getCardById(id):getAvailableTargets(player), function(p) return p == player end)
    end)
    local n = #cards
    if n == 0 or (n == 1 and Fk:getCardById(cards[1]).trueName == "peach") then return nil end
    if not table.find(ai.room:getOtherPlayers(player, false), function(p) return ai:isEnemy(p) end) then return nil end
    zhouxiN[player.id] = n
    return { {}, {} }, n >= 2 and 100 or 30
  end,
})
zhouxi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local total = zhouxiN[ai.player.id] or 3
    local order = total >= 3 and { "distance", "snatch", "slash" } or total == 2 and { "snatch", "slash", "distance" }
      or { "slash", "snatch", "distance" }
    for _, o in ipairs(order) do
      for _, c in ipairs(ai.data[1]) do
        if c:startsWith("tj018__zhouxi_" .. o) then return { c }, 1 end
      end
    end
    return { ai.data[1][1] }, 0
  end,
})
zhouxi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local max = (ai.data[4] or {}).num or 1
    local res = table.filter(targets, function(p) return ai:isEnemy(p) end)
    table.sort(res, function(a, b) return a.hp < b.hp end)
    if #res == 0 then
      res = table.filter(targets, function(p) return not ai:isFriend(p) end)
      if #res == 0 then res = { targets[1] } end
    end
    return table.slice(res, 1, max + 1), 1
  end,
})

return zhouxi
