local baiyi = fk.CreateSkill {
  name = "mini__baiyi",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["mini__baiyi"] = "败移",
  [":mini__baiyi"] = "限定技，出牌阶段，若场上存在已受伤角色，你可以选择其他两名角色，令这两名角色交换座次。",

  ["#mini__baiyi"] = "败移：令其他两名角色交换座次！",

  ["$mini__baiyi1"] = "吾不听公休之言，以致须行此策。",
  ["$mini__baiyi2"] = "诸将无过，且按吾之略再图破敌。",
}

baiyi:addEffect("active", {
  anim_type = "control",
  prompt = "#mini__baiyi",
  can_use = function(self, player)
    return player:usedSkillTimes(baiyi.name, Player.HistoryGame) == 0 and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p:isWounded()
      end)
  end,
  card_num = 0,
  target_num = 2,
  target_filter = function(self, player, to_select, selected)
    return #selected < 2 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    room:swapSeat(effect.tos[1], effect.tos[2])
  end
})

return baiyi
