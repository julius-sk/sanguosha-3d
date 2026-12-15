-- 陈寿「鉴古」用的衍生牌：望梅止渴（图鉴版，文字来自网站模拟器 jinnangpu.html；与 wdls 包的 wd_stop_thirst 不同）
-- 「♣手牌视为【桃】」的锁定视为和回合结束时的清除写在 tj179__jiangu.lua 里（牌的技能不属于任何角色，挂不了触发）。
local skill = fk.CreateSkill {
  name = "tj179__stop_thirst_skill",
}

skill:addEffect("cardskill", {
  prompt = "#tj179__stop_thirst_skill",
  target_num = 1,
  mod_target_filter = Util.TrueFunc,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local to = effect.to
    if to.dead then return end
    room:setPlayerMark(to, "@@tj179__stop_thirst", 1)
    to:filterHandcards()
  end,
})

return skill
