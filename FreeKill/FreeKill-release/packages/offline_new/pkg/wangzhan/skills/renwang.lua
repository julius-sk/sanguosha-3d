
local renwang = fk.CreateSkill {
  name = "wzzz__renwang",
}

Fk:loadTranslationTable{
  ["wzzz__renwang"] = "仁望",
  [":wzzz__renwang"] = "每回合限一次，当其他角色于其出牌阶段内对你使用【杀】或普通锦囊牌时，若你不是此阶段内第一次成为上述牌的目标，"..
  "你可以弃置其一张牌。",

  ["#wzzz__renwang-invoke"] = "仁望：是否弃置 %dest 一张牌？",

  ["$wzzz__renwang1"] = "忍无可忍，无需再忍！",
  ["$wzzz__renwang2"] = "休怪我无情了！",
}

renwang:addEffect(fk.CardUsing, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(renwang.name) and
      not target:isNude() and target.phase == Player.Play and player:usedSkillTimes(renwang.name, Player.HistoryTurn) == 0 and
      table.contains(data.tos, player) and (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        local use = e.data
        return use.from == target and use ~= data and
          (use.card.trueName == "slash" or use.card:isCommonTrick()) and table.contains(use.tos, player)
      end, Player.HistoryPhase) > 0
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = renwang.name,
      prompt = "#wzzz__renwang-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = room:askToChooseCard(player, {
      target = target,
      flag = "he",
      skill_name = renwang.name,
    })
    room:throwCard(id, renwang.name, target, player)
  end,
})

return renwang
