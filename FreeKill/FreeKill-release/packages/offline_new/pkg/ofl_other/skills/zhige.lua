local zhige = fk.CreateSkill {
  name = "ofl__zhige",
}

Fk:loadTranslationTable{
  ["ofl__zhige"] = "止戈",
  [":ofl__zhige"] = "出牌阶段限一次，你可以选择一名攻击范围包含你的其他角色，其选择一项：1.交给你一张【杀】或武器牌；"..
  "2.视为对其攻击范围内你选择的另一名角色使用一张【杀】。",

  ["#ofl__zhige"] = "止戈：选择一名角色，其需交给你一张【杀】或武器牌，否则视为其对你指定的角色使用【杀】",
  ["#ofl__zhige-choose"] = "止戈：选择 %dest 视为使用【杀】的目标",
  ["#ofl__zhige-give"] = "止戈：交给 %src 一张【杀】或武器牌，否则视为对 %dest 使用【杀】",

  ["$ofl__zhige1"] = "天下和而平乱，神器宁而止戈。",
  ["$ofl__zhige2"] = "刀兵纷争既止，国运福祚绵长。",
}

zhige:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl__zhige",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zhige.name) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:inMyAttackRange(player)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local targets = table.filter(room:getOtherPlayers(target, false), function(p)
      return target:inMyAttackRange(p)
    end)
    local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#ofl__zhige-choose::"..target.id,
        skill_name = zhige.name,
        cancelable = false,
        no_indicate = true,
      })[1]
      room:doIndicate(target, { to })
    local card = room:askToCards(target, {
      min_num = 1,
      max_num = 1,
      skill_name = zhige.name,
      include_equip = true,
      cancelable = true,
      pattern = "slash;.|.|.|.|.|weapon",
      prompt = "#ofl__zhige-give:"..player.id..":"..to.id,
    })
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, zhige.name, nil, false, target)
    else
      room:useVirtualCard("slash", nil, target, to, zhige.name, true)
    end
  end,
})

return zhige
