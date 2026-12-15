-- General: 星曹仁 (tj012__xingcaoren)
-- Skill: 阴锋 (tj012__yinfeng)
-- original
local tj012__yinfeng = fk.CreateSkill {
  name = "tj012__yinfeng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj012__yinfeng"] = "阴锋",
  [":tj012__yinfeng"] = "锁定技，当你每回合首次造成伤害后，受伤角色的体力上限减至其体力值且造成或受到的伤害均视为失去体力，直到你的下个回合开始。",

  ["@@tj012__yinfeng"] = "阴锋",
}

tj012__yinfeng:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj012__yinfeng.name) and not data.to.dead and
      player:usedSkillTimes(tj012__yinfeng.name, Player.HistoryTurn) == 0 then
      -- must be the first damage dealt by player this turn
      local events = player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player
      end, Player.HistoryTurn)
      return #events > 0 and events[1].data == data
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    local n = to.maxHp - math.max(to.hp, 0)
    if n > 0 then
      room:changeMaxHp(to, -n)
    end
    if not to.dead then
      room:addTableMarkIfNeed(to, "@@tj012__yinfeng", player.id)
    end
  end,
})

-- damage dealt or taken by a marked character becomes hp loss
tj012__yinfeng:addEffect(fk.DamageInflicted, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and
      (#player:getTableMark("@@tj012__yinfeng") > 0 or
      (data.from and #data.from:getTableMark("@@tj012__yinfeng") > 0))
  end,
  on_use = function(self, event, target, player, data)
    local n = data.damage
    data:preventDamage()
    player.room:loseHp(player, n, tj012__yinfeng.name)
  end,
})

local function clearYinfeng(room, player)
  for _, p in ipairs(room.players) do
    if table.contains(p:getTableMark("@@tj012__yinfeng"), player.id) then
      room:removeTableMark(p, "@@tj012__yinfeng", player.id)
    end
  end
end

tj012__yinfeng:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    clearYinfeng(player.room, player)
  end,
})

tj012__yinfeng:addLoseEffect(function (self, player, is_death)
  clearYinfeng(player.room, player)
end)

return tj012__yinfeng
