-- General: 张道陵 (tj329__zhangdaoling)
-- Skill: 神火 (tj329__shenhuo)
-- original
local shenhuo = fk.CreateSkill {
  name = "tj329__shenhuo",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj329__shenhuo"] = "神火",
  [":tj329__shenhuo"] = "锁定技，你即将造成的伤害视为火焰伤害。当你造成火焰伤害时，你摸一张牌。如果受伤角色红色手牌数大于黑色手牌数，则该伤害+1且受伤角色随机弃置一张红色手牌。",
}

shenhuo:addEffect(fk.PreDamage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shenhuo.name) and data.damageType ~= fk.FireDamage
  end,
  on_use = function(self, event, target, player, data)
    data.damageType = fk.FireDamage
  end,
})

shenhuo:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shenhuo.name) and data.damageType == fk.FireDamage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, shenhuo.name)
    local to = data.to
    if to.dead then return end
    local red = table.filter(to:getCardIds("h"), function (id)
      return Fk:getCardById(id).color == Card.Red
    end)
    local black = table.filter(to:getCardIds("h"), function (id)
      return Fk:getCardById(id).color == Card.Black
    end)
    if #red > #black then
      data:changeDamage(1)
      local can = table.filter(red, function (id)
        return not to:prohibitDiscard(id)
      end)
      if #can > 0 then
        room:throwCard(table.random(can), shenhuo.name, to, to)
      end
    end
  end,
})

return shenhuo
