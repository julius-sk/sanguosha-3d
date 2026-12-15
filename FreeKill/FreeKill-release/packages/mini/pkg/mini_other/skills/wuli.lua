
local wuli = fk.CreateSkill {
  name = "mini__wuli",
}

Fk:loadTranslationTable{
  ["mini__wuli"] = "物理",
  [":mini__wuli"] = "你造成或受到属性伤害后，获得1枚“能量”；"..
  "出牌阶段，若“能量”达到3枚，你可以移去所有“能量”，对一名其他角色造成1点雷电伤害并摸一张牌。",

  ["@mini__wuli"] = "能量",
  ["#mini__wuli"] = "物理：你可以移去所有“能量”，对一名其他角色造成1点雷电伤害并摸一张牌",
}

wuli:addEffect("active", {
  anim_type = "offensive",
  prompt = "#mini__wuli",
  card_num = 0,
  target_num = 1,
  can_use = function (self, player)
    return player:getMark("@mini__wuli") > 2
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:setPlayerMark(player, "@mini__wuli", 0)
    room:damage{
      from = player,
      to = target,
      damage = 1,
      damageType = fk.ThunderDamage,
      skillName = wuli.name,
    }
    if not player.dead then
      player:drawCards(1, wuli.name)
    end
  end,
})

wuli:addEffect(fk.Damage, {
  priority = 0.999,
  anim_type = "special",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(wuli.name) and
      data.damageType ~= fk.NormalDamage
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@mini__wuli", 1)
  end,
})

wuli:addEffect(fk.Damaged, {
  priority = 0.999,
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(wuli.name) and
      data.damageType ~= fk.NormalDamage
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@mini__wuli", 1)
  end,
})

return wuli
