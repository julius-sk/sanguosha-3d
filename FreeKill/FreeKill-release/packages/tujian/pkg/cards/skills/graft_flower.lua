-- 移花接木：目标选择 1.使用一张【杀】；2.交给使用者两张牌（不足两张则全部交出）。
local skill = fk.CreateSkill {
  name = "graft_flower_skill",
}

Fk:loadTranslationTable{
  ["#graft_flower-slash"] = "移花接木：使用一张【杀】，否则交给 %src 两张牌",
  ["#graft_flower-give"] = "移花接木：交给 %src 两张牌",
}

skill:addEffect("cardskill", {
  prompt = "#graft_flower_skill",
  target_num = 1,
  mod_target_filter = function(self, player, to_select, selected, card, extra_data)
    return to_select ~= player and not to_select:isNude()
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local from, to = effect.from, effect.to
    if to.dead then return end
    local use = room:askToUseCard(to, {
      skill_name = "slash",
      pattern = "slash",
      prompt = "#graft_flower-slash:" .. from.id,
      cancelable = true,
      extra_data = { bypass_times = true },
      event_data = effect,
    })
    if use then
      use.extraUse = true
      room:useCard(use)
      return
    end
    if from.dead or to.dead or to:isNude() then return end
    local all = to:getCardIds("he")
    local cards = all
    if #all > 2 then
      cards = room:askToCards(to, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = skill.name,
        prompt = "#graft_flower-give:" .. from.id,
        cancelable = false,
      })
    end
    room:moveCardTo(cards, Card.PlayerHand, from, fk.ReasonGive, skill.name, nil, false, to)
  end,
})

return skill
