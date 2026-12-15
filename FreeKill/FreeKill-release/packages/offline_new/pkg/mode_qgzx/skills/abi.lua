
local abi = fk.CreateSkill{
  name = "abi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["abi"] = "阿鼻",
  [":abi"] = "锁定技，你受到伤害后，你对造成伤害的角色造成1点属性伤害。",

  ["$abi"] = "阿鼻地狱，雷火皆来。",
}

abi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(abi.name) and
      data.from and not data.from.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.from } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local natures = {}
    for k, _ in pairs(Fk.damage_nature) do
      if k ~= fk.NormalDamage then
        table.insert(natures, k)
      end
    end
    local nature = #natures > 0 and room:tableRandomPick(natures) or fk.NormalDamage
    room:damage{
      from = player,
      to = data.from,
      damage = 1,
      damageType = nature,
      skillName = abi.name,
    }
  end
})

return abi