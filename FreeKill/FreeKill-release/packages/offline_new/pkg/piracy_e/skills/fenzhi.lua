
local fenzhi = fk.CreateSkill {
  name = "ofl__fenzhi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__fenzhi"] = "焚志",
  [":ofl__fenzhi"] = "锁定技，你造成伤害改为火焰伤害；有角色受到火焰伤害后，你摸一张牌或令一号位回复1点体力。",

  ["ofl__fenzhi_recover"] = "%dest回复1点体力",
}

fenzhi:addEffect(fk.PreDamage, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fenzhi.name)
  end,
  on_use = function(self, event, target, player, data)
    data.damageType = fk.FireDamage
  end,
})

fenzhi:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fenzhi.name) and data.damageType == fk.FireDamage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw1" }
    local to = room:getPlayerBySeat(1)
    if to:isWounded() and not to.dead then
      table.insert(choices, "ofl__fenzhi_recover::"..to.id)
    end
    local choice = room:askToChoice(player, {
      skill_name = fenzhi.name,
      choices = choices,
    })
    if choice == "draw1" then
      player:drawCards(1, fenzhi.name)
    else
      room:doIndicate(player, { to })
      room:recover {
        who = to,
        num = 1,
        recoverBy = player,
        skillName = fenzhi.name,
      }
    end
  end,
})

return fenzhi