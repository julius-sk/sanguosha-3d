
local skill = fk.CreateSkill {
  name = "#ty__yushou__savage_assault_skill",
}

local savage_assault_skill = Fk.skills["savage_assault_skill"] --[[ @as CardSkill ]]

skill:addEffect("cardskill", {
  prompt = "#ty__yushou",
  min_target_num = 1,
  mod_target_filter = function (self, player, to_select, selected, card, extra_data)
    return to_select ~= player
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = savage_assault_skill.onEffect,
})

skill:addAI(Fk.Ltk.AI.newCardSkillStrategy {
  keep_value = 3.36,
  use_value = 3.9,
  use_priority = 3.5,

  on_effect = function(self, logic, effect)
    logic:damage({
      from = effect.from,
      to = effect.to,
      card = effect.card,
      damage = 1,
      damageType = fk.NormalDamage,
      skillName = skill.name
    })
  end,
})

return skill
