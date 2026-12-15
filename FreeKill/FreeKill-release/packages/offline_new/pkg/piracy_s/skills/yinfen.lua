
local yinfen = fk.CreateSkill {
  name = "ofl__yinfen",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__yinfen"] = "隐焚",
  [":ofl__yinfen"] = "限定技，当一名角色造成属性伤害时，你可以令此伤害在未横置角色间传导（每名角色至多传导一次）。",

  ["#ofl__yinfen-invoke"] = "隐焚：是否令 %dest 造成的此伤害会在未横置角色间传导？",
}

yinfen:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yinfen.name) and
      player:usedSkillTimes(yinfen.name, Player.HistoryGame) == 0 and
      data.from and data.damageType ~= fk.NormalDamage
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yinfen.name,
      prompt = "#ofl__yinfen-invoke::"..data.from.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.beginnerOfTheDamage = true
    local targets = table.filter(room:getOtherPlayers(data.to), function(p)
      return not p.chained
    end)
    table.insertTable(data.chain_table or {}, targets)
    data.extra_data = data.extra_data or {}
    data.extra_data.ofl__yinfen = data.extra_data.ofl__yinfen or {}
    table.insertTableIfNeed(data.extra_data.ofl__yinfen, targets)
  end,
})

yinfen:addEffect(fk.DamageFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.ofl__yinfen
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = data.extra_data.ofl__yinfen
    data.extra_data.ofl__yinfen = nil
    for _, p in ipairs(targets) do
      if p:isAlive() then
        room:sendLog{
          type = "#ChainDamage",
          from = p.id,
        }
        local dmg = {
          from = data.from,
          to = p,
          damage = data.damage,
          damageType = data.damageType,
          card = data.card,
          skillName = data.skillName,
          chain = true,
          parent = data,
        }
        room:damage(dmg)
      end
    end
  end,
})

return yinfen
