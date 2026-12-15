
local bohua = fk.CreateSkill{
  name = "bohua",
  related_skills = { "kuojian" },
}

Fk:loadTranslationTable{
  ["bohua"] = "擘画",
  [":bohua"] = "一名角色的摸牌阶段开始时，你可以令其此阶段摸牌数-1，然后该角色本回合获得技能〖扩谏〗。"..
  "此回合结束时，若其未发动〖扩谏〗，则此技能本轮失效。",

  ["#bohua-invoke"] = "擘画：你可以令 %dest 此阶段摸牌数-1、本回合获得“扩谏”",

  ["$bohua1"] = "",
  ["$bohua2"] = "",
}

bohua:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(bohua.name) and target.phase == Player.Draw and
      not data.skipped
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = bohua.name,
      prompt = "#bohua-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(target, "bohua-phase", 1)
    room:handleAddLoseSkills(target, "kuojian")
    room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
      room:handleAddLoseSkills(target, "-kuojian")
    end)
  end,
})

bohua:addEffect(fk.DrawNCards, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("bohua-phase") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.n = data.n - player:getMark("bohua-phase")
  end,
})

bohua:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(bohua.name) and
      player:usedSkillTimes(bohua.name, Player.HistoryTurn) > 0 and
      target:usedSkillTimes("kuojian", Player.HistoryTurn) <= 0
  end,
  on_use = function (self, event, target, player, data)
    player.room:invalidateSkill(player, bohua.name, "-round")
  end,
})

return bohua
