
local fenluan = fk.CreateSkill {
  name = "fenluan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["fenluan"] = "焚乱",
  [":fenluan"] = "锁定技，你无法响应火焰伤害的牌；每当你受到火焰伤害后，你下次发动〖恶援〗时，改为选择所有其他角色。",

  ["@@fenluan"] = "焚乱",

  ["$fenluan1"] = "",
  ["$fenluan2"] = "",
}

fenluan:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fenluan.name) and
      data.card.damage_type == fk.FireDamage
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive(player)
  end,
})

fenluan:addEffect(fk.Damaged, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(fenluan.name) and
      data.damageType == fk.FireDamage
  end,
  on_use = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@fenluan", 1)
  end,
})

return fenluan
