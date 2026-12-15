
local nabi = fk.CreateSkill {
  name = "ofl__weisi_nabi&",
}

Fk:loadTranslationTable{
  ["ofl__weisi_nabi&"] = "纳陛",
  [":ofl__weisi_nabi&"] = "每轮限一次，一号位回合结束后，你获得一个额外的回合。",
}

nabi:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target.seat == 1 and target.phase == Player.Finish and
      table.contains(player:getTableMark("@[ofl__weisi]"), nabi.name) and
      player:usedSkillTimes(nabi.name, Player.HistoryRound) == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:gainAnExtraTurn(true, nabi.name)
  end,
})

return nabi
