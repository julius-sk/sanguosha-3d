local wd__kenjian = fk.CreateSkill {
  name = "wd__kenjian"
}

Fk:loadTranslationTable{
  ['wd__kenjian'] = '恳谏',
  ['wd__kenjian_draw'] = '其摸一张牌',
  ['wd__kenjian_discard'] = '其弃置一张手牌',
  ['#wd__kenjian-choice'] = '恳谏：选择令 %dest 执行的一项',
  [':wd__kenjian'] = '出牌阶段限一次，你可以选择一名其他角色并选择一项：1.其摸一张牌；2.其弃置一张手牌。',
}

wd__kenjian:addEffect('active', {
  anim_type = "control",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(wd__kenjian.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return false
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select.id ~= player.id
  end,
  on_use = function(self, room, effect)
    local player = room:getPlayerById(effect.from)
    local target = room:getPlayerById(effect.tos[1])
    local choices = {"wd__kenjian_draw"}
    if not target:isKongcheng() then
      table.insert(choices, "wd__kenjian_discard")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = wd__kenjian.name,
      prompt = "#wd__kenjian-choice::"..target.id
    })
    if choice == "wd__kenjian_draw" then
      target:drawCards(1, wd__kenjian.name)
    else
      room:askToDiscard(target, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = wd__kenjian.name,
        cancelable = false
      })
    end
  end,
})

return wd__kenjian
