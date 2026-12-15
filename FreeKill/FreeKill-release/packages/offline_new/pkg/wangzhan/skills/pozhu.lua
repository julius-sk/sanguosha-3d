
local pozhu = fk.CreateSkill {
  name = "wzzz__pozhu",
}

Fk:loadTranslationTable{
  ["wzzz__pozhu"] = "破竹",
  [":wzzz__pozhu"] = "出牌阶段，你可以弃置一张牌，并展示一名其他角色的一张手牌，"..
  "若展示牌与你弃置的牌花色不同，你对其造成1点伤害，然后此技能失效。",

  ["#wzzz__pozhu"] = "破竹：弃一张牌，展示一名其他角色的一张手牌，若花色不同则对其造成1点伤害",

  ["$wzzz__pozhu1"] = "吴垒如朽木腐草，王师军锋所至必土崩瓦解。",
  ["$wzzz__pozhu2"] = "昔魏武遗恨江矶，今大军复至，问何来东风？"
}

pozhu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#wzzz__pozhu",
  card_num = 1,
  target_num = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, cards)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local suit1 = Fk:getCardById(effect.cards[1]).suit
    room:throwCard(effect.cards, pozhu.name, player, player)
    if player.dead or target:isKongcheng() then return end
    local card = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = pozhu.name,
    })
    local suit2 = Fk:getCardById(card).suit
    target:showCards(card)
    if not target.dead and suit1 ~= suit2 and not table.contains({ suit1, suit2 }, Card.NoSuit) then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = pozhu.name,
      }
      room:invalidateSkill(player, pozhu.name, "-phase")
    end
  end,
})

return pozhu
