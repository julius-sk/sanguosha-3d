
local hengren = fk.CreateSkill {
  name = "hengren",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["hengren"] = "横刃",
  [":hengren"] = "转换技，其他角色出牌阶段：阳，开始时；阴，结束时，若其本阶段有【杀】的剩余使用次数，你可以使用一张【杀】"..
  "（将占用其次数且伤害+1）。",

  ["#hengren-use"] = "横刃：你可以使用一张【杀】（占用 %dest 的使用【杀】次数且伤害+1）",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToPlayCard(player, {
      pattern = "slash",
      skill_name = hengren.name,
      prompt = "#hengren-use::"..target.id,
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = false,
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local use = table.simpleClone(event:getCostData(self).extra_data)
    use.additionalDamage = (use.additionalDamage or 0) + 1
    room:useCard(use)
    if not use.extraUse then
      target:addCardUseHistory(use.card.trueName, 1)
    end
  end,
}

hengren:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target ~= player and player:hasSkill(hengren.name) and target.phase == Player.Play and
      player:getSwitchSkillState(hengren.name) == fk.SwitchYang then
      local card = Fk:cloneCard("slash")
      local skill = card.skill
      local n = skill:getMaxUseTime(target, Player.HistoryPhase, card, nil)
      if n == nil then
        return false
      else
        return math.max(n - target:usedCardTimes("slash", Player.HistoryPhase), 0) > 0
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

hengren:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target ~= player and player:hasSkill(hengren.name) and target.phase == Player.Play and
      player:getSwitchSkillState(hengren.name) == fk.SwitchYin then
      local card = Fk:cloneCard("slash")
      local skill = card.skill
      local n = skill:getMaxUseTime(target, Player.HistoryPhase, card, nil)
      if n == nil then
        return false
      else
        return math.max(n - target:usedCardTimes("slash", Player.HistoryPhase), 0) > 0
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

return hengren
