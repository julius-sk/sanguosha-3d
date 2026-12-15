-- General: 谋吴懿 (tj131__mouwuyi)
-- Skill: 庇部 (tj131__bibu)
-- adapted from tenyear/pkg/tenyear_mou/skills/bibu.lua

local tj131__bibu = fk.CreateSkill {
  name = "tj131__bibu",
}

Fk:loadTranslationTable {
  ["tj131__bibu"] = "庇部",
  [":tj131__bibu"] = "你的上家和下家每回合首次成为【杀】或普通锦囊牌的唯一目标时， 你可以摸一张牌并令此牌的目标改为你。你的上家和下家每回合首次使用【杀】或普通锦囊牌后，你可以摸一张牌，然后可以视为使用此牌。",

  ["#tj131__bibu1-invoke"] = "庇部：是否摸一张牌，令以 %dest 为目标使用的%arg，改为以你为目标？",
  ["#tj131__bibu2-invoke"] = "庇部：你可以摸一张牌，然后可以视为使用【%arg】",
  ["#tj131__bibu-use"] = "庇部：你可以视为使用【%arg】",

}

tj131__bibu:addEffect(fk.TargetConfirming, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj131__bibu.name) and data:isOnlyTarget(target) and
        (target:getNextAlive() == player or player:getNextAlive() == target) and
        (data.card.trueName == "slash" or data.card:isCommonTrick()) and data.from ~= player
        and table.find(data:getExtraTargets({ bypass_distances = true, bypass_times = true }), function(p, index, array)
          return p == player
        end) then
      local room = player.room
      local bibuRecord = target:getMark("tj131__bibu_record-turn-noclear")
      if bibuRecord == 0 then
        room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
          local use = e.data
          if
            table.contains(use.tos, target) and
            (use.card.trueName == "slash" or use.card:isCommonTrick()) and
            not table.find(use.tos, function(p) return p ~= target end)
          then
            bibuRecord = e.id
            room:setPlayerMark(target, "tj131__bibu_record-turn-noclear", e.id)
            return true
          end
        end, Player.HistoryTurn)
      end

      return bibuRecord == room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true).id
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj131__bibu.name,
      prompt = "#tj131__bibu1-invoke::" .. target.id .. ":" .. data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    if data:cancelCurrentTarget() then
      data:addTarget(player)
    end
    player:drawCards(1, tj131__bibu.name)
  end,
})

tj131__bibu:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj131__bibu.name) and
        (target:getNextAlive() == player or player:getNextAlive() == target) and
        (data.card.trueName == "slash" or data.card:isCommonTrick()) and
        not data.card.is_passive then
      local room = player.room
      local use_events = room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        local use = e.data
        return use.from == target and (use.card.trueName == "slash" or use.card:isCommonTrick())
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].id == room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
          .id
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj131__bibu.name,
      prompt = "#tj131__bibu2-invoke:::" .. data.card.name,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, tj131__bibu.name)
    if not player.dead then
      room:askToUseVirtualCard(player, {
        name = data.card.name,
        skill_name = tj131__bibu.name,
        prompt = "#tj131__bibu-use:::" .. data.card.name,
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
    end
  end,
})

-- ①替友方挡下敌方的牌：伤害牌只在自己体力更充裕时挡；②摸一张牌无代价，总是发动
tj131__bibu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2] or ""
    if not prompt:startsWith("#tj131__bibu1-invoke") then return true end
    local player = ai.player
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not (to and use) or not ai:isFriend(to) or ai:isFriend(use.data.from) then return false end
    if not use.data.card.is_damage_card then return true end
    return player.hp > to.hp or (player.hp == to.hp and player.hp >= 3)
  end,
})
-- ②视为使用同名牌：挑收益最高的目标，收益不为正就不用
tj131__bibu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "virtual_viewas" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local extra = ai.data[4] or {}
    local name = (extra.all_choices or extra.choices or {})[1]
    if not name then return nil end
    local card = Fk:cloneCard(name)
    card.skillName = self.skill_name
    -- 只会选单个目标：借刀杀人这类要副目标/多目标的牌不用（只给一个目标会出错）
    if card.trueName == "collateral" or (card.skill:getMinTargetNum(ai.player) or 0) > 1 then return nil end
    local best, best_val = nil, 0
    local targets = ai:getEnabledTargets()
    if #targets == 0 then
      -- 无需选目标的牌（如南蛮入侵）：按默认目标估值
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = card:getDefaultTarget(ai.player, extra), card = card }
      end)
      if v > 0 then return { {}, {} }, v end
      return nil
    end
    for _, p in ipairs(targets) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = card }
      end)
      if v > best_val then best, best_val = p, v end
    end
    if not best then return nil end
    return { {}, { best } }, best_val
  end,
})

return tj131__bibu
