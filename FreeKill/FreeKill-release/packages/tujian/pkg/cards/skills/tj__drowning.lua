-- 水淹七军（改）：对至多两名角色使用。第一名目标受到 1 点雷电伤害并弃置一张牌，其余目标受到 1 点雷电伤害并摸一张牌。
local skill = fk.CreateSkill {
  name = "tj__drowning_skill",
}

skill:addEffect("cardskill", {
  prompt = "#tj__drowning_skill",
  min_target_num = 1,
  max_target_num = 2,
  mod_target_filter = Util.TrueFunc,
  target_filter = Util.CardTargetFilter,
  on_use = function(self, room, use)
    use.extra_data = use.extra_data or {}
    use.extra_data.tj_drowning_first = use.tos[1] and use.tos[1].id
  end,
  on_effect = function(self, room, effect)
    local from, to = effect.from, effect.to
    if to.dead then return end
    local first = (effect.extra_data or {}).tj_drowning_first == to.id
    room:damage({
      from = from,
      to = to,
      card = effect.card,
      damage = 1,
      damageType = fk.ThunderDamage,
      skillName = skill.name,
    })
    if to.dead then return end
    if first then
      room:askToDiscard(to, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = skill.name,
        cancelable = false,
      })
    else
      to:drawCards(1, skill.name)
    end
  end,
})

return skill
