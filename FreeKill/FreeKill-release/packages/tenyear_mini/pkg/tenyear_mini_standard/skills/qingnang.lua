
local qingnang = fk.CreateSkill {
  name = "ty_m__qingnang",
}

Fk:loadTranslationTable{
  ["ty_m__qingnang"] = "青囊",
  [":ty_m__qingnang"] = "出牌阶段限一次，你可以弃置一张牌并令一名角色回复1点体力。"..
  "若你弃置的牌为红色，则可以再次发动此技能。",

  ["#ty_m__qingnang"] = "青囊：弃置一张牌，令一名角色回复1点体力，若弃置红色牌则可再次发动",

  ["$ty_m__qingnang1"] = "",
  ["$ty_m__qingnang2"] = "",
}

qingnang:addEffect("active", {
  anim_type = "support",
  prompt = "#ty_m__qingnang",
  max_phase_use_time = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:isWounded()
  end,
  target_num = 1,
  card_num = 1,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local yes = Fk:getCardById(effect.cards[1]).color == Card.Red
    room:throwCard(effect.cards, qingnang.name, player, player)
    if target:isWounded() then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = qingnang.name,
      }
    end
    if yes then
      player:setSkillUseHistory(qingnang.name, 0, Player.HistoryPhase)
    end
  end,
})

return qingnang
