-- Unit: 藤甲兵 (tj310__tengjiabing) / Skill: 蛮勇 (tj310__manyong)  -- original
local manyong = fk.CreateSkill {
  name = "tj310__manyong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj310__manyong"] = "蛮勇",
  [":tj310__manyong"] = "锁定技，你免疫火焰伤害以外的所有伤害，你受到的火焰伤害+1，你的上家或下家受到【南蛮入侵】的伤害+1。你死亡后，杀死你的角色体力上限-1。",
}

manyong:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(manyong.name) then return false end
    if target == player then return true end
    return data.card and data.card.trueName == "savage_assault" and
      (player:getNextAlive() == target or player:getLastAlive() == target)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    if target ~= player or data.damageType == fk.FireDamage then
      data:changeDamage(1)
    else
      data:preventDamage()
    end
  end,
})

manyong:addEffect(fk.Deathed, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(manyong.name, false, true) and data.killer and not data.killer.dead
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:changeMaxHp(data.killer, -1)
  end,
})

return manyong
