local skill = fk.CreateSkill {
  name = "wd_let_off_enemy_skill",
}

Fk:loadTranslationTable{
  ["#wd_let_off_enemy-choice"] = "欲擒故纵：选择对 %dest 执行一种牌的效果",
}

skill:addEffect("cardskill", {
  prompt = "#wd_let_off_enemy_skill",
  mod_target_filter = function (self, player, to_select, selected, card, extra_data)
    return to_select ~= player
  end,
  target_num = 1,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local player = effect.from
    local target = effect.to
    if target.dead then return end
    target:drawCards(1, skill.name)
    if player.dead or target.dead then return end
    local choices = {"duel"}
    if not target:isAllNude() then
      table.insert(choices, 1, "dismantlement")
    end
    if not target:isKongcheng() then
      table.insert(choices, "fire_attack")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = skill.name,
      prompt = "#wd_let_off_enemy-choice::"..target.id
    })
    if choice ~= "fire_attack" then
      room:broadcastPlaySound("./packages/standard_cards/audio/card/".. (player.gender == General.Male and "male/" or "female/") .. choice)
    else
      room:broadcastPlaySound("./packages/maneuvering/audio/card/".. (player.gender == General.Male and "male/" or "female/") .. "fire_attack")
    end
    room:doIndicate(player, {target})
    Fk:cloneCard(choice).skill:onEffect(room, effect)
  end,
})

return skill
