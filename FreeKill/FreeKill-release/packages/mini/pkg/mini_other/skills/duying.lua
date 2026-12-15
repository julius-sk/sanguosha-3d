local duying = fk.CreateSkill {
  name = "mini__duying",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__duying"] = "独营",
  [":mini__duying"] = "锁定技，每轮限三次，一名角色的回合结束时，若你本轮没有对其他角色使用过牌，你摸两张牌。",

  ["$mini__duying1"] = "以关心为旗号的操控，都是耍流氓！",
  ["$mini__duying2"] = "我门前的事谁敢管？",
}

duying:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(duying.name) and
      player:usedSkillTimes(duying.name, Player.HistoryRound) < 3 and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        return e.data.from == player and
          table.find(e.data.tos, function (p)
            return p ~= player
          end) ~= nil
      end, Player.HistoryRound) == 0
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, duying.name)
  end,
})

return duying
