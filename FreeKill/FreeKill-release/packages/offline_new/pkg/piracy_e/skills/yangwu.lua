local yangwu = fk.CreateSkill {
  name = "ofl__yangwu",
}

Fk:loadTranslationTable{
  ["ofl__yangwu"] = "扬武",
  [":ofl__yangwu"] = "出牌阶段限一次，你可以选择一名手牌数大于你的角色，观看其所有手牌并获得其一张牌。",

  ["#ofl__yangwu"] = "扬武：选择一名角色，观看其所有手牌并获得其一张牌",
}

yangwu:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl__yangwu",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(yangwu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:getHandcardNum() > player:getHandcardNum()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local card_data = {{ "$Hand", target:getCardIds("h") }}
    if #target:getCardIds("e") > 0 then
      table.insert(card_data, { "$Equip", target:getCardIds("e") })
    end
    local card = room:askToChooseCard(player, {
      target = target,
      flag = { card_data = card_data },
      skill_name = yangwu.name,
    })
    room:obtainCard(player, card, false, fk.ReasonPrey, player, yangwu.name)
  end,
})

return yangwu
