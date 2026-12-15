
local anchao = fk.CreateSkill({
  name = "ofl_qg__anchao",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["ofl_qg__anchao"] = "暗潮",
  [":ofl_qg__anchao"] = "锁定技，己方角色的回合结束时，若此回合该角色没有造成伤害，则获得1枚“暗潮”标记；若该角色造成过伤害，则移去所有“暗潮”标记。"..
  "己方角色的回合开始时，若该角色有“暗潮”标记，则本回合摸牌阶段多摸X张牌，对敌方角色造成的伤害+X（X为“暗潮”标记数）。",

  ["@ofl_qg__anchao"] = "暗潮",
}

anchao:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(anchao.name) and
      player:isFriend(target) and not target.dead
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if #room.logic:getActualDamageEvents(1, function (e)
      return e.data.from == target
    end, Player.HistoryTurn) == 0 then
      room:addPlayerMark(target, "@ofl_qg__anchao", 1)
    else
      room:setPlayerMark(target, "@ofl_qg__anchao", 0)
    end
  end,
})

anchao:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(anchao.name) and
      player:isFriend(target) and target:getMark("@ofl_qg__anchao") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(target, "ofl_qg__anchao-turn", target:getMark("@ofl_qg__anchao"))
  end,
})

anchao:addEffect(fk.DrawNCards, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("ofl_qg__anchao-turn") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.n = data.n + player:getMark("ofl_qg__anchao-turn")
  end,
})

anchao:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("ofl_qg__anchao-turn") > 0 and player:isEnemy(data.to)
  end,
  on_use = function (self, event, target, player, data)
    data:changeDamage(player:getMark("ofl_qg__anchao-turn"))
  end,
})

return anchao
