local feihuo = fk.CreateSkill{
  name = "feihuo",
  tags = { Skill.Compulsory },
  related_skills = { "mimeng" },
}

Fk:loadTranslationTable{
  ["feihuo"] = "绯祸",
  [":feihuo"] = "锁定技，每轮开始时，你令所有其他角色获得〖迷朦〗。一名角色〖迷朦〗可用次数大于2时，该角色非锁定技失效。",

  ["$feihuo1"] = "",
  ["$feihuo2"] = "",
}

feihuo:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(feihuo.name) and
      table.find(player.room.alive_players, function(p)
        return p ~= player and not p:hasSkill("mimeng", true)
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p:hasSkill("mimeng", true) and not p.dead then
        room:setPlayerMark(p, "mimeng_src-noclear", player)
        room:handleAddLoseSkills(p, "mimeng")
      end
    end
  end,
})

feihuo:addEffect("invalidity", {
  recheck_invalidity = true,
  invalidity_func = function(self, from, skill)
    return from:hasSkill("mimeng", true) and from:usedEffectTimes("mimeng", Player.HistoryGame) + 2 < from:getMark("mimeng") and
      skill:isPlayerSkill(from) and not skill:hasTag(Skill.Compulsory)
  end,
})

return feihuo
