-- 毒【杀】（用户 2026-12-11 裁定）：造成伤害时，使用者可以防止此伤害，改为令目标失去等量体力。
local skill = fk.CreateSkill {
  name = "tj_poison__slash_skill",
}

Fk:loadTranslationTable{
  ["#tj_poison__slash-invoke"] = "毒杀：你可以防止对 %dest 造成的 %arg 点伤害，改为令其失去等量体力",
}

local slash_skill = Fk.skills["slash_skill"] --[[ @as ActiveSkill ]]

skill:addEffect("cardskill", {
  prompt = function(self, player, selected_cards)
    -- 原来调用的 slash_skill:getPrompt 在引擎里不存在，界面一显示提示就报错；改为直接借用【杀】的提示函数
    local p = slash_skill.prompt
    if type(p) == "function" then
      local ok, ret = pcall(p, self, player, selected_cards)
      if ok and ret then return ret end
      return "#slash_skill"
    end
    return p or "#slash_skill"
  end,
  max_phase_use_time = 1,
  target_num = 1,
  can_use = slash_skill.canUse,
  mod_target_filter = slash_skill.modTargetFilter,
  target_filter = slash_skill.targetFilter,
  on_effect = function(self, room, effect)
    room:damage({
      from = effect.from,
      to = effect.to,
      card = effect.card,
      damage = 1,
      damageType = fk.TjPoisonDamage,
      skillName = skill.name,
    })
  end,
})

skill:addEffect(fk.DamageCaused, {
  global = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card and data.card.name == "tj_poison__slash" and
      not data.chain and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = skill.name,
      prompt = "#tj_poison__slash-invoke::" .. data.to.id .. ":" .. data.damage,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n, to = data.damage, data.to
    data:preventDamage()
    room:loseHp(to, n, skill.name)
  end,
})

return skill
