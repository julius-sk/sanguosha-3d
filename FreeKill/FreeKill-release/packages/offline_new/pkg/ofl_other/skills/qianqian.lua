
local qianqian = fk.CreateSkill {
  name = "qianqian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["qianqian"] = "慊慊",
  [":qianqian"] = "锁定技，你每回合使用的首张牌不能为<font color='red'>♥</font>。",
}

qianqian:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player:hasSkill(qianqian.name) and
      player:getMark("qianqian-turn") == 0 and
      Fk:currentRoom():getCurrent() ~= nil then
      return card:matchVSPattern(".|.|heart")
    end
  end,
})

qianqian:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianqian.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "qianqian-turn", 1)
  end,
})

qianqian:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    local room = player.room
    if #room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      return e.data.from == player
    end, Player.HistoryTurn) > 0 then
      room:setPlayerMark(player, "qianqian-turn", 1)
    end
  end
end)

return qianqian
