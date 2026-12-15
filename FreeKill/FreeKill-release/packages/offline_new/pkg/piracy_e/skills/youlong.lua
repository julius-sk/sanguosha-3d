local youlong = fk.CreateSkill {
  name = "mhsj__youlong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mhsj__youlong"] = "游龙",
  [":mhsj__youlong"] = "锁定技，你造成的伤害改为冰霜伤害，受到冰霜伤害的角色直到其下回合结束：其摸牌阶段摸牌数-1，你+1；"..
  "其计算距离时+1，你-1；其不能响应你使用的牌。",

  ["@@mhsj__youlong"] = "游龙",
}

youlong:addEffect(fk.PreDamage, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(youlong.name)
  end,
  on_use = function(self, event, target, player, data)
    data.damageType = fk.IceDamage
  end,
})

youlong:addEffect(fk.Damaged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(youlong.name) and
      data.damageType == fk.IceDamage and not target.dead
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(target, "@@mhsj__youlong", 1)
  end,
})

youlong:addEffect(fk.TurnEnd, {
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@mhsj__youlong", 0)
  end,
})

youlong:addEffect(fk.DrawNCards, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(youlong.name) then
      if target == player then
        return table.find(player.room.alive_players, function (p)
          return p:getMark("@@mhsj__youlong") > 0
        end)
      else
        return target:getMark("@@mhsj__youlong") > 0
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    if target == player then
      room:notifySkillInvoked(player, youlong.name, "drawcard")
      data.n = data.n + #table.filter(room.alive_players, function (p)
        return p:getMark("@@mhsj__youlong") > 0
      end)
    else
      room:notifySkillInvoked(player, youlong.name, "control")
      data.n = data.n - 1
    end
  end,
})

youlong:addEffect("distance", {
  correct_func = function (self, from, to)
    local n = 0
    if from:hasSkill(youlong.name) then
      n = n - #table.filter(Fk:currentRoom().alive_players, function (p)
        return p:getMark("@@mhsj__youlong") > 0
      end)
    end
    if from:getMark("@@mhsj__youlong") > 0 then
      n = n + #table.filter(Fk:currentRoom().alive_players, function (p)
        return p:hasSkill(youlong.name)
      end)
    end
    return n
  end,
})

youlong:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(youlong.name) and
      table.find(player.room.alive_players, function (p)
        return p:getMark("@@mhsj__youlong") > 0
      end)
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(player.room.alive_players) do
      if p:getMark("@@mhsj__youlong") > 0 then
        data:setDisresponsive(p)
      end
    end
  end,
})

return youlong