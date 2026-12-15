local zhuying = fk.CreateSkill {
  name = "ofl2__zhuying",
}

Fk:loadTranslationTable{
  ["ofl2__zhuying"] = "驻营",
  [":ofl2__zhuying"] = "当你受到伤害时，你可以弃置两张牌，令此伤害-1；若这两张牌类别相同，你摸一张牌。",

  ["#ofl2__zhuying-invoke"] = "驻营：你可以弃置两张牌，令此伤害-1，若类别相同则摸一张牌",
}

zhuying:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zhuying.name) and
      #player:getCardIds("he") > 1
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 2,
      max_num = 2,
      include_equip = true,
      skill_name = zhuying.name,
      cancelable = true,
      prompt = "#ofl2__zhuying-invoke",
      skip = true,
    })
    if #card > 1 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    data:changeDamage(-1)
    local cards = event:getCostData(self).cards or {}
    local yes = Fk:getCardById(cards[1]).type == Fk:getCardById(cards[2]).type
    room:throwCard(cards, zhuying.name, player, player)
    if yes and not player.dead then
      player:drawCards(1, zhuying.name)
    end
  end,
})

return zhuying
