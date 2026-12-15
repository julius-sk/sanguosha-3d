
local moubian = fk.CreateSkill{
  name = "sxfy__moubian",
  related_skills = { "sxfy__zhouxi" },
}

Fk:loadTranslationTable{
  ["sxfy__moubian"] = "谋变",
  [":sxfy__moubian"] = "准备阶段，你可以<a href='#RuMoDesc'><font color='red'>入魔</font></a>，并获得〖骤袭〗。",

  ["#sxfy__moubian-invoke"] = "谋变：你可以入魔并获得“骤袭”",
}

moubian:addEffect(fk.EventPhaseStart, {
  anim_type = "big",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(moubian.name) and player.phase == Player.Start and
      not player:hasSkill("#rumo", true)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "#rumo", nil, false, true)
    room:handleAddLoseSkills(player, "sxfy__zhouxi")
  end,
})

moubian:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return moubian
