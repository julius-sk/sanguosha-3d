local lihai = fk.CreateSkill {
  name = "lihai",
  tags = { Skill.GrowUp },
}

Fk:loadTranslationTable{
  ["lihai"] = "犁海",
  [":lihai"] = "<a href='GrowUpSkill'>成器（2）</a>，出牌阶段结束时，若你场上的装备牌为全场最多，你〖承帆〗的点数区间上限+1、"..
  "摸牌阶段摸牌数+1，然后你将下个弃牌阶段改为摸牌阶段。进学：你累计使用四张点数不在〖承帆〗区间内的牌。",

  ["@lihai_growup"] = "犁海 进学",

  ["$lihai1"] = "他年三江一统，必将放眼四海。",
  ["$lihai2"] = "克定东南一统，志开江左千秋。",
}

lihai:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lihai.name) and player.phase == Player.Play and
      table.every(player.room.alive_players, function (p)
        return #player:getCardIds("e") >= #p:getCardIds("e")
      end) and
      player:usedSkillTimes(lihai.name, Player.HistoryGame) < 2 and player:getMark("@lihai_growup") == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.general == "miniamb__sunquan" then
      player.general = "miniamb2__sunquan"
      room:broadcastProperty(player, "general")
    elseif player.deputyGeneral == "miniamb__sunquan" then
      player.deputyGeneral = "miniamb2__sunquan"
      room:broadcastProperty(player, "deputyGeneral")
    end
    room:addPlayerMark(player, "chengfan_update", 1)
    room:addPlayerMark(player, "lihai_draw", 1)
    room:setPlayerMark(player, "lihai_phase", 1)
    if player:usedSkillTimes(lihai.name, Player.HistoryGame) < 2 then
      room:setPlayerMark(player, "@lihai_growup", 4)
    end
  end,
})

lihai:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(lihai.name, true) and
      player:usedSkillTimes(lihai.name, Player.HistoryGame) == 1 and
      data.card.number > 0 and
      (data.card.number < 10 or data.card.number > 11 + player:getMark("chengfan_update"))
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@lihai_growup", 1)
    if player:getMark("@lihai_growup") == 0 then
      if player.general == "miniamb2__sunquan" then
        player.general = "miniamb__sunquan"
        room:broadcastProperty(player, "general")
      elseif player.deputyGeneral == "miniamb2__sunquan" then
        player.deputyGeneral = "miniamb__sunquan"
        room:broadcastProperty(player, "deputyGeneral")
      end
    end
  end,
})

lihai:addEffect(fk.DrawNCards, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("lihai_draw") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.n = data.n + player:getMark("lihai_draw")
  end,
})

lihai:addEffect(fk.EventPhaseChanging, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.phase == Player.Discard and player:getMark("lihai_phase") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.phase = Player.Draw
    player.room:setPlayerMark(player, "lihai_phase", 0)
  end,
})

lihai:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "@lihai_growup", 0)
  if player.general == "miniamb2__sunquan" then
    player.general = "miniamb__sunquan"
    room:broadcastProperty(player, "general")
  elseif player.deputyGeneral == "miniamb2__sunquan" then
    player.deputyGeneral = "miniamb__sunquan"
    room:broadcastProperty(player, "deputyGeneral")
  end
end)

return lihai
