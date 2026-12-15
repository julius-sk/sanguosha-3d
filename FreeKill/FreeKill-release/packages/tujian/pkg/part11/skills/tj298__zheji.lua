-- Unit: 陷阵营 (tj298__xianzhenying) / Skill: 折戟 (tj298__zheji)  -- original
local zheji = fk.CreateSkill {
  name = "tj298__zheji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj298__zheji"] = "折戟",
  [":tj298__zheji"] = "锁定技，你距离1以内角色拼点没赢时，其攻击范围-1且无法使用武器特效直到其下个回合结束。你受到伤害时，你对伤害来源造成等量伤害。",
  ["@@tj298__zheji"] = "折戟",
}

zheji:addEffect(fk.PindianResultConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(zheji.name) then return false end
    local tos = table.filter({ data.from, data.to }, function(p)
      return p ~= data.winner and not p.dead and (p == player or player:distanceTo(p) <= 1)
    end)
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      -- 持续到其下个回合结束：若现在就是其回合，本回合结束时不清除
      room:setPlayerMark(p, "@@tj298__zheji", room.current == p and 2 or 1)
    end
  end,
})

zheji:addEffect(fk.TurnEnd, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj298__zheji") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:removePlayerMark(player, "@@tj298__zheji", 1)
  end,
})

zheji:addEffect("atkrange", {
  global = true,
  correct_func = function(self, from, to)
    if from:getMark("@@tj298__zheji") > 0 then return -1 end
  end,
})

zheji:addEffect("invalidity", {
  global = true,
  invalidity_func = function(self, from, skill)
    if from:getMark("@@tj298__zheji") > 0 then
      local name = skill:getSkeleton().attached_equip
      return type(name) == "string" and Fk:cloneCard(name).sub_type == Card.SubtypeWeapon
    end
  end,
})

zheji:addEffect(fk.DamageInflicted, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zheji.name) and data.from and not data.from.dead and
      data.from ~= player and data.damage > 0 and data.skillName ~= zheji.name
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:damage{ from = player, to = data.from, damage = data.damage, skillName = zheji.name }
  end,
})

return zheji
