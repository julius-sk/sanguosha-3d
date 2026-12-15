-- General: tj252__lukai (陆凯)  Skill: tj252__zhongzhuang (忠壮)
-- original (mechanic follows the official Lu Kai "zhongzhuang")
local skill = fk.CreateSkill {
  name = "tj252__zhongzhuang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj252__zhongzhuang"] = "忠壮",
  [":tj252__zhongzhuang"] = "锁定技，当你使用【杀】造成伤害时，若你的攻击范围：小于3，则此伤害+1；大于3，则此伤害改为1。",
}

skill:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(skill.name) and data.card and data.card.trueName == "slash" and
      player.room.logic:damageByCardEffect() then
      local n = player:getAttackRange()
      return n < 3 or (n > 3 and data.damage > 1)
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getAttackRange() < 3 then
      room:notifySkillInvoked(player, skill.name, "offensive")
      data:changeDamage(1)
    else
      room:notifySkillInvoked(player, skill.name, "negative")
      data:changeDamage(1 - data.damage)
    end
  end,
})

return skill
