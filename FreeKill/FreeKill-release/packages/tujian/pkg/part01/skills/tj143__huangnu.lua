-- General: tj143__weizhangxingcai (威张星彩)  Skill: tj143__huangnu (煌怒)
-- adapted from tenyear/pkg/tenyear_wei/skills/huangnu.lua (GPL-3.0)
local tj143__huangnu = fk.CreateSkill {
  name = "tj143__huangnu",
}

Fk:loadTranslationTable{
  ["tj143__huangnu"] = "煌怒",
  [":tj143__huangnu"] = "出牌阶段或受到伤害后，你可选择一项执行： ①选择一名角色并令其随机弃置一张你选择的一种类型的牌； ②视为使用一张无次数限制的【杀】； ③令一名角色本回合下次使用牌无效。 执行后随机恢复X个不同的已废除的装备栏（不足则全恢复），若恢复数不足X则此技能失效至本回合结束。(X为此技能本回合发动的次数)",

  ["#tj143__huangnu-invoke"] = "煌怒：你可以选择一项发动",
  ["tj143__huangnu_discard"] = "令一名角色随机弃置一张你指定类别的牌",
  ["tj143__huangnu_slash"] = "视为使用【杀】",
  ["tj143__huangnu_negate"] = "令一名角色本回合下次使用牌无效",
  ["#tj143__huangnu-discard"] = "煌怒：令一名角色随机弃置一张你指定类别的牌",
  ["#tj143__huangnu-slash"] = "煌怒：视为使用【杀】",
  ["#tj143__huangnu-negate"] = "煌怒：令一名角色本回合下次使用牌无效",
  ["@@tj143__huangnu-turn"] = "煌怒",

}

tj143__huangnu:addAuxActiveSkill("tj143__huangnu_active", {
  interaction = UI.OptionBox { options = { "basic", "trick", "equip" }, direct_send = true },
  card_num = 0,
  card_filter = Util.FalseFunc,
  target_num = 1,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and not to_select:isNude()
  end,
})

tj143__huangnu:addEffect("active", {
  anim_type = "support",
  prompt = "#tj143__huangnu-invoke",
  interaction = function(self, player)
    local all_choices = {
      "tj143__huangnu_discard",
      "tj143__huangnu_slash",
      "tj143__huangnu_negate"
    }
    local choices = table.simpleClone(all_choices)
    local slash = Fk:cloneCard("slash")
    slash.skillName = tj143__huangnu.name
    if #slash:getAvailableTargets(player, { bypass_times = true }) == 0 then
      table.remove(choices, 2)
    end
    if table.every(Fk:currentRoom().alive_players, function(p)
      return p:isNude()
    end) then
      table.remove(choices, 1)
    end
    return UI.OptionBox {
      options = choices,
      all_options = all_choices,
      direct_send = true
    }
  end,
  min_card_num = 0,
  card_filter = Util.FalseFunc,
  target_num = 0,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local skillName = tj143__huangnu.name
    local player = effect.from
    local choice = effect.interaction_data
    local x = player:usedSkillTimes(skillName)
    if choice == "tj143__huangnu_discard" then
      local to = table.find(room.alive_players, function(p)
        return not p:isNude()
      end)
      if to then
        choice = "basic"
        local success, dat = room:askToUseActiveSkill(player, {
          skill_name = "tj143__huangnu_active",
          prompt = "#tj143__huangnu-discard",
          cancelable = false,
          skip = true,
        })
        if success and dat then
          choice = dat.interaction
          to = dat.targets[1]
        end
        local cards = table.filter(to:getCardIds("he"), function(id)
          local c = Fk:getCardById(id)
          return c:getTypeString() == choice and not to:prohibitDiscard(c)
        end)
        if #cards > 0 then
          room:throwCard(room:tableRandomPick(cards), skillName, to, to)
        end
      end
    elseif choice == "tj143__huangnu_slash" then
      room:askToUseVirtualCard(player, {
        name = "slash",
        skill_name = skillName,
        prompt = "#tj143__huangnu-slash",
        cancelable = false,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
      if player.dead then return end
    elseif choice == "tj143__huangnu_negate" then
      room:setPlayerMark(room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room.alive_players,
        skill_name = skillName,
        prompt = "#tj143__huangnu-negate",
        cancelable = false,
      })[1], "@@tj143__huangnu-turn", 1)
    end
    local sealedSlots = table.filter(player.sealedSlots, function(slot)
      return slot ~= Player.JudgeSlot
    end)
    if #sealedSlots < x then
      room:resumePlayerArea(player, sealedSlots)
      room:invalidateSkill(player, skillName, "-turn")
    else
      local slotsToResume = room:tableRandomPick(sealedSlots, x)
      room:resumePlayerArea(player, slotsToResume)
    end
  end,
})

tj143__huangnu:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj143__huangnu-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj143__huangnu-turn", 0)
    data:setNullified()
  end,
})

tj143__huangnu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_cost = function(self, event, target, player, data)
    local skillName = tj143__huangnu.name
    local room = player.room
    local all_choices = {
      "tj143__huangnu_discard",
      "tj143__huangnu_slash",
      "tj143__huangnu_negate",
      "Cancel"
    }
    local choices = table.simpleClone(all_choices)
    local slash = Fk:cloneCard("slash")
    slash.skillName = skillName
    if #slash:getAvailableTargets(player, { bypass_times = true }) == 0 then
      table.remove(choices, 2)
    end
    if table.every(room.alive_players, function(p)
      return p:isNude()
    end) then
      table.remove(choices, 1)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = skillName,
      prompt = "#tj143__huangnu-invoke"
    })
    if choice ~= "Cancel" then
      event:setCostData(self, {
        from = player,
        cards = {},
        tos = {},
        interaction_data = choice
      })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@diagnostic disable-next-line assign-type-mismatch
    local skill = Fk.skills[tj143__huangnu.name] ---@type ActiveSkill
    skill:onUse(player.room, event:getCostData(self))
  end,
})

-- AI
local function hasSlashTarget(ai)
  local slash = Fk:cloneCard("slash")
  slash.skillName = tj143__huangnu.name
  return table.find(slash:getAvailableTargets(ai.player, { bypass_times = true }), function(p)
    return ai:isEnemy(p)
  end) ~= nil
end
local function discardTarget(ai, list)
  local best
  for _, p in ipairs(list or ai.room.alive_players) do
    if ai:isEnemy(p) and not p:isNude() and (best == nil or #p:getCardIds("he") > #best:getCardIds("he")) then
      best = p
    end
  end
  return best
end
-- pick: free slash at an enemy > make an enemy discard > (when damaged) negate the current enemy's next card
local function huangnuChoice(ai, choices, allow_negate)
  if table.contains(choices, "tj143__huangnu_slash") and hasSlashTarget(ai) then return "tj143__huangnu_slash" end
  if table.contains(choices, "tj143__huangnu_discard") and discardTarget(ai) then return "tj143__huangnu_discard" end
  if allow_negate and table.contains(choices, "tj143__huangnu_negate") and ai.room.current and
    ai:isEnemy(ai.room.current) then
    return "tj143__huangnu_negate"
  end
end
tj143__huangnu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if ai.data[1] == "virtual_viewas" then -- the free slash: best enemy
        local card = Fk:cloneCard("slash")
        card.skillName = self.skill_name
        local best, best_v = nil, -100000
        for _, p in ipairs(card:getAvailableTargets(ai.player, { bypass_times = true })) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = { p }, card = card }
          end)
          if v > best_v then best, best_v = p, v end
        end
        if not best then return nil end
        return { {}, { best } }, best_v
      elseif ai.data[1] == "tj143__huangnu_active" then -- discard: richest enemy, equipment first
        local to = discardTarget(ai, ai:getEnabledTargets()) or ai:getEnabledTargets()[1]
        if not to then return nil end
        local kind = #to:getCardIds("e") > 0 and "equip" or "basic"
        return { {}, { to }, kind }, 1
      end
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    local choice = spec and huangnuChoice(ai, spec.choices or spec.options or {}, false)
    if not choice then return nil end
    return { {}, {}, choice }, choice == "tj143__huangnu_slash" and 120 or 60
  end,
})
tj143__huangnu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    return { huangnuChoice(ai, ai.data[1], true) or "Cancel" }, 1
  end,
})
-- negate: the current player if an enemy, else any enemy
tj143__huangnu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local pick = (ai.room.current and ai:isEnemy(ai.room.current) and table.contains(targets, ai.room.current)
      and ai.room.current) or table.find(targets, function(p) return ai:isEnemy(p) end) or targets[1]
    return { pick }, 1
  end,
})

return tj143__huangnu
