-- General: 吕玲绮 (tj327__lvlingqi) / Skill: 无双 (tj327__wushuang)
-- adapted from mobile/pkg/mobile_mougong/skills/wushuang.lua (FreeKill community package, GPL-3.0)
local mouWushuang = fk.CreateSkill {
  name = "tj327__wushuang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj327__wushuang"] = "无双",
  [":tj327__wushuang"] = "锁定技，①你使用的【杀】需两张【闪】才能抵消；与你进行【决斗】的角色每次需要打出两张【杀】。②每回合限一次，若对方没有使用或者打出【杀】或【闪】，则此【杀】或【决斗】对其造成的伤害+1。",

}

mouWushuang:addEffect(fk.DamageCaused, {
  mute = true,
  times = function(self, player)
    return 1 - player:usedEffectTimes(self.name)
  end,
  can_trigger = function(self, event, target, player, data)
    if
      not (
        target == player and
        player:hasSkill(mouWushuang.name) and
        data.card and
        table.contains({ "slash", "duel" }, data.card.trueName) and
        player:usedEffectTimes(self.name) == 0
      )
    then
      return false
    end

    local effectEvent = player.room.logic:getCurrentEvent():findParent(GameEvent.CardEffect)
    if effectEvent then
      local effectData = effectEvent.data
      if not table.contains((effectData.extra_data or {}).mouWushuangTargets or {}, data.to) then
        return false
      end

      if effectData.card.trueName == "slash" then
        return not table.find(effectData.cardsResponded or {},
          function(card) return card.trueName == "jink"
        end)
      elseif effectData.card.trueName == "duel" then
        return #player.room.logic:getEventsByRule(GameEvent.RespondCard, 1, function(e)
          local responseData = e.data
          return
            responseData.card.trueName == "slash" and
            responseData.responseToEvent == effectData and
            responseData.from == data.to
        end, nil, Player.HistoryTurn) == 0
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:notifySkillInvoked(player, mouWushuang.name, "offensive")
    player:broadcastSkillInvoke(mouWushuang.name, math.random(3, 4))
    data:changeDamage(1)
  end,
})

---@type TrigSkelSpec<AimFunc>
local spec = {
  on_use = function(self, event, target, player, data)
    local to = (event == fk.TargetConfirmed and data.card.trueName == "duel") and data.from or data.to
    player.room:notifySkillInvoked(player, mouWushuang.name, "offensive")
    if data.card.trueName == "duel" and to:hasSkill("wushuang") then
      player:broadcastSkillInvoke(mouWushuang.name, math.random(5, 6))
    else
      player:broadcastSkillInvoke(mouWushuang.name, math.random(1, 2))
    end

    data:setResponseTimes(2, to)
    data.extra_data = data.extra_data or {}
    data.extra_data.mouWushuangTargets = data.extra_data.mouWushuangTargets or {}
    table.insertIfNeed(data.extra_data.mouWushuangTargets, to)
  end,
}

mouWushuang:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(mouWushuang.name) and
      table.contains({ "slash", "duel" }, data.card.trueName)
  end,
  on_use = spec.on_use,
})

mouWushuang:addEffect(fk.TargetConfirmed, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mouWushuang.name) and data.card.trueName == "duel"
  end,
  on_use = spec.on_use,
})

return mouWushuang
