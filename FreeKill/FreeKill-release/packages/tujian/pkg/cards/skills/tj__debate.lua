-- 舌战群儒（用户自制牌，文字见网站 cards.json）：出牌阶段，对除你以外的所有角色使用。
-- 你展示一张手牌，目标角色需依次展示一张与所展示牌相同花色的手牌，否则该角色受到1点伤害。
local skill = fk.CreateSkill {
  name = "tj__debate_skill",
}

Fk:loadTranslationTable{
  ["#tj__debate-show"] = "舌战群儒：展示一张手牌，其他角色需展示相同花色的手牌，否则受到1点伤害",
  ["#tj__debate-answer"] = "舌战群儒：展示一张%arg手牌，否则受到 %src 造成的1点伤害",
}

skill:addEffect("cardskill", {
  prompt = "#tj__debate_skill",
  can_use = Util.CanUseFixedTarget,
  mod_target_filter = function(self, player, to_select, selected, card, distance_limited)
    return to_select ~= player
  end,
  on_action = function(self, room, use, finished)
    if finished then return end
    -- 生效前：使用者展示一张手牌，定下花色
    local from = use.from
    if from.dead or from:isKongcheng() then return end
    local ids = room:askToCards(from, {
      min_num = 1, max_num = 1, include_equip = false,
      skill_name = skill.name, prompt = "#tj__debate-show", cancelable = false,
    })
    if #ids == 0 then return end
    from:showCards(ids)
    use.extra_data = use.extra_data or {}
    use.extra_data.tj__debate_suit = Fk:getCardById(ids[1]):getSuitString()
    use.extra_data.tj__debate_suit_log = Fk:getCardById(ids[1]):getSuitString(true)
  end,
  on_effect = function(self, room, effect)
    local from, to = effect.from, effect.to
    local suit = (effect.extra_data or {}).tj__debate_suit
    -- 使用者没有手牌可展示（或展示的牌无花色）时，没有花色可比，此牌无事发生
    if not suit or suit == "nosuit" or to.dead then return end
    local ids = {}
    if not to:isKongcheng() then
      ids = room:askToCards(to, {
        min_num = 1, max_num = 1, include_equip = false,
        pattern = ".|.|" .. suit .. "|hand",
        skill_name = skill.name,
        prompt = "#tj__debate-answer:" .. from.id .. "::" .. effect.extra_data.tj__debate_suit_log,
        cancelable = true,
      })
    end
    if #ids > 0 then
      to:showCards(ids)
    else
      room:damage{ from = from.dead and nil or from, to = to, card = effect.card, damage = 1, skillName = skill.name }
    end
  end,
})

return skill
