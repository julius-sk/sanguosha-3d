
local shitian = fk.CreateSkill {
  name = "shitian",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["shitian"] = "噬天",
  [":shitian"] = "<a href='ctzy__confront'>对弈技</a>，每轮限一次，对手使用伤害牌时，你可以令其判定，若不为♠，你令此牌无效。",

  ["#shitian-invoke"] = "噬天：你可以令 %dest 判定，若为不为♠，此%arg无效",
}

shitian:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player:getNextAlive() and player:hasSkill(shitian.name) and
      #player.room:getAlivePlayers(false) == 2 and data.card.is_damage_card and
      player:usedSkillTimes(shitian.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = shitian.name,
      prompt = "#shitian-invoke::"..target.id..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = target,
      reason = shitian.name,
      pattern = ".|.|^spade",
    }
    room:judge(judge)
    if judge:matchPattern() then
      data:setNullified()
    end
  end,
})

return shitian
