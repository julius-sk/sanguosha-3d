-- 撒豆成兵：对你使用。若你的势力为神，摸 X 张牌；否则将手牌摸至 X 张（X 为体力上限且最多为 5）。
local skill = fk.CreateSkill {
  name = "bean_soldiers_skill",
}

skill:addEffect("cardskill", {
  prompt = "#bean_soldiers_skill",
  mod_target_filter = Util.TrueFunc,
  can_use = Util.CanUseToSelf,
  on_effect = function(self, room, effect)
    local to = effect.to
    if to.dead then return end
    local x = math.min(to.maxHp, 5)
    if to.kingdom == "god" then
      to:drawCards(x, skill.name)
    elseif to:getHandcardNum() < x then
      to:drawCards(x - to:getHandcardNum(), skill.name)
    end
  end,
})

return skill
