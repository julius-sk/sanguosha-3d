
local shenjiang = fk.CreateSkill {
  name = "ofl__shenjiang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__shenjiang"] = "神降",
  [":ofl__shenjiang"] = "锁定技，你化神时，将你的体力调整为化神前的两倍，并弃置装备区所有武器和进攻坐骑。",
}

shenjiang:addEffect(fk.EventAcquireSkill, {
  anim_type = "special",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(shenjiang.name) and
      data.skill == self
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player.hp = math.min(2 * player.hp, player.maxHp)
    room:broadcastProperty(player, "hp")
    local cards = player:getEquipCards(Card.SubtypeWeapon)
    table.insertTable(cards, player:getEquipCards(Card.SubtypeOffensiveRide))
    if #cards > 0 then
      room:throwCard(cards, shenjiang.name, player, player)
    end
  end,
})

return shenjiang
