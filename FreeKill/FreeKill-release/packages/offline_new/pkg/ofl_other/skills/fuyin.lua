
local fuyin = fk.CreateSkill {
  name = "ofl_ex__fuyin",
  tags = { Skill.Compulsory },
  related_skills = { "m_ex__huoji", "m_ex__kanpo" },
}

Fk:loadTranslationTable{
  ["ofl_ex__fuyin"] = "父荫",
  [":ofl_ex__fuyin"] = "锁定技，手牌数不小于你的角色使用【杀】或【决斗】指定你为目标后，此牌对你无效。"..
  "若你未受伤，你视为拥有〖火计〗〖看破〗。",
}

fuyin:addEffect(fk.TargetSpecified, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return data.to == player and player:hasSkill(fuyin.name) and
      table.contains({ "slash", "duel" }, data.card.trueName) and
      data.from and data.from:getHandcardNum() >= player:getHandcardNum()
  end,
  on_use = function(self, event, target, player, data)
    data:setNullified(player)
  end,
})

---@type TrigSkelSpec<TrigFunc>
local spec = {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuyin.name, true)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:hasSkill(fuyin.name, true) and not player:isWounded() then
      room:handleAddLoseSkills(player, "m_ex__huoji|m_ex__kanpo")
    else
      room:handleAddLoseSkills(player, "-m_ex__huoji|-m_ex__kanpo")
    end
  end,
}

fuyin:addEffect(fk.HpChanged, spec)
fuyin:addEffect(fk.MaxHpChanged, spec)
fuyin:addEffect(fk.EventAcquireSkill, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.skill:getSkeleton() == fuyin
  end,
  on_use = spec.on_use,
})
fuyin:addEffect(fk.EventLoseSkill, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.skill:getSkeleton() == fuyin
  end,
  on_use = spec.on_use,
})

return fuyin
