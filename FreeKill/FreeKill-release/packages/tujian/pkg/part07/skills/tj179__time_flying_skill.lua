-- 陈寿「鉴古」用的衍生牌：斗转星移（图鉴版，文字来自网站模拟器 jinnangpu.html；与引擎里随机分配体力的 time_flying 不同）
local skill = fk.CreateSkill {
  name = "tj179__time_flying_skill",
}

skill:addEffect("cardskill", {
  prompt = "#tj179__time_flying_skill",
  target_num = 1,
  mod_target_filter = function(self, player, to_select, selected, card, extra_data)
    return to_select ~= player and to_select.hp > player.hp
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local from, to = effect.from, effect.to
    if not to.dead then
      room:loseHp(to, 1, skill.name)
    end
    if not from.dead and from:isWounded() then
      room:recover{ who = from, num = 1, recoverBy = from, skillName = skill.name, card = effect.card }
    end
  end,
})

return skill
