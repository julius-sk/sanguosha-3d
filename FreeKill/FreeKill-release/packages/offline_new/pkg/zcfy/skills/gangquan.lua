
local gangquan = fk.CreateSkill {
  name = "sxfy__gangquan",
}

Fk:loadTranslationTable{
  ["sxfy__gangquan"] = "罡拳",
  [":sxfy__gangquan"] = "每回合限一次，当你使用【杀】指定唯一目标时，你可以令目标角色的上家与下家（除你以外）也成为此【杀】目标。",

  ["#sxfy__gangquan-invoke"] = "罡拳：你可以令 %dest 的上家和下家也成为此【杀】目标",
}

gangquan:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(gangquan.name) and
      data.card.trueName == "slash" and data:isOnlyTarget(data.to) and
      player:usedSkillTimes(gangquan.name, Player.HistoryTurn) == 0 then
      for _, p in ipairs({ data.to:getNextAlive(), data.to:getLastAlive() }) do
        if table.contains(data:getExtraTargets({ bypass_distances = true }), p) and p ~= player then
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = gangquan.name,
      prompt = "#sxfy__gangquan-invoke::"..data.to.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs({ data.to:getNextAlive(), data.to:getLastAlive() }) do
      if table.contains(data:getExtraTargets({ bypass_distances = true }), p) and p ~= player then
        player.room:doIndicate(player, { p })
        data:addTarget(p)
      end
    end
  end,
})

return gangquan
