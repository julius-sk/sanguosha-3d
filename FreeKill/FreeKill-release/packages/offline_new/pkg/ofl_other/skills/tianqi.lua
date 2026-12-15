
local tianqi = fk.CreateSkill {
  name = "tianqi",
  tags = { Skill.Wake },
  related_skills = { "shouxin" },
}

Fk:loadTranslationTable{
  ["tianqi"] = "天泣",
  [":tianqi"] = "觉醒技，准备阶段，若你拥有至少3枚“龙怒”标记，或当你进入濒死状态时，你减1点体力上限并回复所有体力，" ..
  "然后你对所有男性角色造成1点雷电伤害并获得技能〖守心〗。",
}

local tianqiOnUse = function(self, event, target, player, data)
  ---@type string
  local skillName = tianqi.name
  local room = player.room

  room:changeMaxHp(player, -1)
  if not player:isAlive() then
    return false
  end

  local recoverNum = player.maxHp - player.hp
  if recoverNum > 0 then
    room:recover{
      who = player,
      num = recoverNum,
      recoverBy = player,
      skillName = skillName,
    }
  end

  for _, p in  ipairs(room:getAlivePlayers()) do
    if p:isMale() and p:isAlive() then
      room:damage{
        from = player,
        to = p,
        damage = 1,
        damageType = fk.ThunderDamage,
        skillName = skillName,
      }
    end
  end

  if player:isAlive() then
    room:handleAddLoseSkills(player, "shouxin")
  end
end

tianqi:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player.phase == Player.Start and
      player:hasSkill(tianqi.name) and
      player:usedSkillTimes(tianqi.name, Player.HistoryGame) == 0 and
      player:getMark("@longchen_longnu") >= 3
  end,
  on_use = tianqiOnUse,
})

tianqi:addEffect(fk.EnterDying, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player.hp < 1 and
      player:hasSkill(tianqi.name) and
      player:usedSkillTimes(tianqi.name, Player.HistoryGame) == 0
  end,
  on_use = tianqiOnUse,
})

return tianqi
