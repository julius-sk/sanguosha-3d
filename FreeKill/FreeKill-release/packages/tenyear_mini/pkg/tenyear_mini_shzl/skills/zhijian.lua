
local zhijian = fk.CreateSkill {
  name = "ty_m__zhijian",
}

Fk:loadTranslationTable{
  ["ty_m__zhijian"] = "直谏",
  [":ty_m__zhijian"] = "出牌阶段，你可以将一张装备牌置于一名其他角色的装备区里（可替换原装备），然后你摸一张牌。"..
  "若其因此被替换了装备，则该角色也摸一张牌。",

  ["#ty_m__zhijian"] = "直谏：将一张装备牌置入其他角色装备区，摸一张牌，若替换装备则其也摸一张牌",

  ["$ty_m__zhijian1"] = "请恕老臣直言！",
  ["$ty_m__zhijian2"] = "为臣者，当冒死以谏！",
}

zhijian:addEffect("active", {
  anim_type = "support",
  card_num = 1,
  target_num = 1,
  prompt = "#ty_m__zhijian",
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeEquip
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and #selected_cards == 1 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local yes = target:canMoveCardIntoEquip(effect.cards[1], false)
    room:moveCardIntoEquip(target, effect.cards[1], zhijian.name, true, player)
    if not player.dead then
      player:drawCards(1, zhijian.name)
    end
    if yes and not target.dead then
      target:drawCards(1, zhijian.name)
    end
  end,
})

return zhijian
