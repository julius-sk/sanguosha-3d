-- 落井下石（用户自制牌，文字见网站 cards.json；不在牌堆里，界李儒「绝策」转化使用）：
-- 出牌阶段，对所有其他已受伤的角色使用。你对目标角色各造成1点伤害。
local skill = fk.CreateSkill {
  name = "tj__stone_skill",
}

skill:addEffect("cardskill", {
  prompt = "#tj__stone_skill",
  can_use = Util.CanUseFixedTarget,
  mod_target_filter = function(self, player, to_select, selected, card, distance_limited)
    return to_select ~= player and to_select:isWounded()
  end,
  on_effect = function(self, room, effect)
    if effect.to.dead then return end
    room:damage{
      from = effect.from,
      to = effect.to,
      card = effect.card,
      damage = 1,
      skillName = skill.name,
    }
  end,
})

return skill
