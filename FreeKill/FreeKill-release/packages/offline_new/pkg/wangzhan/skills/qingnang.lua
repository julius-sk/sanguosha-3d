
local qingnang = fk.CreateSkill{
  name = "wzzz__qingnang",
  dynamic_desc = function (self, player, lang)
    if player:getMark("wzzz__jishi") == self.name then
      return "wzzz__qingnang_limited"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__qingnang"] = "青囊",
  [":wzzz__qingnang"] = "出牌阶段限一次，你可以弃置一张手牌并选择一名本回合未以此法选择过的角色回复1点体力，"..
  "若你弃置的牌为红色，你可以重复此流程。",

  [":wzzz__qingnang_limited"] = "限定技，出牌阶段，你可以弃置一张手牌并选择一名本回合未以此法选择过的角色回复1点体力，"..
  "若你弃置的牌为红色，你可以重复此流程。",

  ["#wzzz__qingnang"] = "青囊：弃置一张手牌，令一名角色回复1点体力，若弃置了红色牌则可以继续发动",
  ["#wzzz__qingnang-invoke"] = "青囊：你可以继续对本阶段未选择过的角色发动“青囊”",

  ["$wzzz__qingnang1"] = "普济众生，乃行医本分。",
  ["$wzzz__qingnang2"] = "先来一剂补药。",
}

qingnang:addEffect("active", {
  anim_type = "support",
  prompt = "#wzzz__qingnang",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    if player:getMark("wzzz__jishi") == qingnang.name then
      return player:usedSkillTimes(qingnang.name, Player.HistoryGame) == 0
    else
      return player:usedSkillTimes(qingnang.name, Player.HistoryPhase) == 0
    end
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, cards)
    return #selected == 0 and to_select:isWounded() and not table.contains(player:getTableMark("wzzz__qingnang-turn"), to_select.id)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(player, "wzzz__qingnang-turn", target.id)
    local yes = Fk:getCardById(effect.cards[1]).color == Card.Red
    room:throwCard(effect.cards, qingnang.name, player, player)
    if target:isWounded() and not target.dead then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = qingnang.name,
      }
    end
    if yes and not player.dead and not player:isKongcheng() then
      local targets = table.filter(room.alive_players, function (p)
        return p:isWounded() and not table.contains(player:getTableMark("wzzz__qingnang-turn"), p.id)
      end)
      if #targets > 0 then
        room:askToUseActiveSkill(player, {
          skill_name = qingnang.name,
          prompt = "#wzzz__qingnang-invoke",
          cancelable = true,
        })
      end
    end
  end,
})

return qingnang
