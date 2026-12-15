local wushuang = fk.CreateSkill {
  name = "mini_mou__wushuang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini_mou__wushuang"] = "无双",
  [":mini_mou__wushuang"] = "锁定技，你使用的【杀】需连续使用两张【闪】才能抵消；" ..
  "当你使用【决斗】指定目标后，或当你成为【决斗】的目标后，你令其打出【杀】响应此【决斗】的方式改为需连续打出两张【杀】。" ..
  "你每回合首次使用【杀】或【决斗】造成伤害时，此伤害+1。",

  ["$mini_mou__wushuang1"] = "吾驰骋天下，未尝见不败之敌！",
  ["$mini_mou__wushuang2"] = "待吾亲自出马，汝便知何为天下无双！",
  ["$mini_mou__wushuang3"] = "得吾二三之力，亦可驰骋四方！",
  ["$mini_mou__wushuang4"] = "龙驹腾，画戟戾，鬼神难挡！",
  ["$mini_mou__wushuang5"] = "天风起，秋水寒，举世无双！",
  ["$mini_mou__wushuang6"] = "吾乘赤兔行九州，当如烈火燎于莽原！",
}

wushuang:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  audio_index = { 3, 4 },
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wushuang.name) and
      data.card and table.contains({ "slash", "duel" }, data.card.trueName) and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

---@type TrigSkelSpec<AimFunc>
local spec = {
  on_use = function(self, event, target, player, data)
    local to = (event == fk.TargetConfirmed and data.card.trueName == "duel") and data.from or data.to
    player.room:notifySkillInvoked(player, wushuang.name, "offensive")
    if data.card.trueName == "duel" and to:hasSkill("wushuang") then
      player:broadcastSkillInvoke(wushuang.name, math.random(5, 6))
    else
      player:broadcastSkillInvoke(wushuang.name, math.random(1, 2))
    end

    data:setResponseTimes(2, to)
    data.extra_data = data.extra_data or {}
    data.extra_data.wushuangTargets = data.extra_data.wushuangTargets or {}
    table.insertIfNeed(data.extra_data.wushuangTargets, to)
  end,
}

wushuang:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(wushuang.name) and
      table.contains({ "slash", "duel" }, data.card.trueName)
  end,
  on_use = spec.on_use,
})

wushuang:addEffect(fk.TargetConfirmed, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wushuang.name) and data.card.trueName == "duel"
  end,
  on_use = spec.on_use,
})

return wushuang
