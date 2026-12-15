
local jinqu = fk.CreateSkill {
  name = "wzzz__jinqu",
}

Fk:loadTranslationTable{
  ["wzzz__jinqu"] = "进趋",
  [":wzzz__jinqu"] = "结束阶段，你可以摸两张牌，然后将手牌弃置至X+1张（X为你于此回合内发动过〖奇制〗的次数）。",

  ["#wzzz__jinqu-invoke"] = "进趋：是否摸两张牌，然后将手牌弃至%arg？",

  ["$wzzz__jinqu1"] = "此时不战，更待何时。",
  ["$wzzz__jinqu2"] = "万不可贻误战机。",
}

jinqu:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jinqu.name) and player.phase == Player.Finish
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = jinqu.name,
      prompt = "#wzzz__jinqu-invoke:::"..(1 + player:usedSkillTimes("wzzz__qizhi", Player.HistoryTurn))
    })
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, jinqu.name)
    if player.dead then return end
    local n = player:getHandcardNum() - player:usedSkillTimes("wzzz__qizhi", Player.HistoryTurn) - 1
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
