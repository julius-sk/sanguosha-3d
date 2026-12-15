
local tongxin = fk.CreateSkill {
  name = "wzzz__tongxin",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__tongxin"] = "同心",
  [":wzzz__tongxin"] = "（团队模式中失去此技能）限定技，出牌阶段开始时，你可以令你本回合使用的第一张【杀】攻击范围+2。",

  ["#wzzz__tongxin-invoke"] = "同心：你可以令你本回合使用的第一张【杀】攻击范围+2",
}

tongxin:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tongxin.name) and player.phase == Player.Play and
      player:usedSkillTimes(tongxin.name, Player.HistoryGame) == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tongxin.name,
      prompt = "#wzzz__tongxin-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "wzzz__tongxin-turn", 1)
  end,
})

tongxin:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and
      player:getMark("wzzz__tongxin-turn") > 0 and data.card.trueName == "slash"
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "wzzz__tongxin-turn", 0)
  end,
})

tongxin:addEffect("targetmod", {
  distance_limit_func = function (self, player, skill, card, to)
    if player:getMark("wzzz__tongxin-turn") > 0 and card and card.trueName == "slash" then
      return 2
    end
  end,
})

tongxin:addEffect(fk.GameStart, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(tongxin.name, true) and
      (player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode"))
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:handleAddLoseSkills(player, "-wzzz__tongxin")
  end,
})

return tongxin
