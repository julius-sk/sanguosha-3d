
local jinqu = fk.CreateSkill {
  name = "ty_m__jinqu",
}

Fk:loadTranslationTable{
  ["ty_m__jinqu"] = "进趋",
  [":ty_m__jinqu"] = "结束阶段，你可以摸三张牌，若如此做，你将手牌弃置至X张（X为你本轮发动过〖奇制〗的次数+1）。",

  ["#ty_m__jinqu-invoke"] = "进趋：是否摸三张牌，然后将手牌弃至%arg？",

  ["$ty_m__jinqu1"] = "",
  ["$ty_m__jinqu2"] = "",
}

jinqu:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jinqu.name) and player.phase == Player.Finish
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jinqu.name,
      prompt = "#ty_m__jinqu-invoke:::"..(1 + player:usedSkillTimes("ty_m__qizhi", Player.HistoryRound))
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(3, jinqu.name)
    if player.dead then return end
    local n = player:getHandcardNum() - player:usedSkillTimes("ty_m__qizhi", Player.HistoryRound) - 1
    if n > 0 then
      player.room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = jinqu.name,
        cancelable = false,
      })
    end
  end,
})

return jinqu
