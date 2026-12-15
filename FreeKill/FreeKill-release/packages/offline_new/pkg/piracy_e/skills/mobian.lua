local mobian = fk.CreateSkill {
  name = "ofl__mobian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__mobian"] = "魔变",
  [":ofl__mobian"] = "锁定技，你入魔时，将你的体力值和体力上限调整为入魔前体力值的一半，并弃置装备区所有防具、防御坐骑和判定区的牌。",
}

mobian:addEffect(fk.EventAcquireSkill, {
  anim_type = "special",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(mobian.name) and
      data.skill == self
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player.maxHp = (player.maxHp + 1) // 2
    player.hp = math.min((player.hp + 1) // 2, player.maxHp)
    room:broadcastProperty(player, "maxHp")
    room:broadcastProperty(player, "hp")
    local cards = player:getEquipCards(Card.SubtypeArmor)
    table.insertTable(cards, player:getEquipCards(Card.SubtypeDefensiveRide))
    table.insertTable(cards, player:getCardIds("j"))
    if #cards > 0 then
      room:throwCard(cards, mobian.name, player, player)
    end
  end,
})

return mobian
