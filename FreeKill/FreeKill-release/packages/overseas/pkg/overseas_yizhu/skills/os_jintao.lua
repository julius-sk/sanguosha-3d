local jintao = fk.CreateSkill {
  name = "os__jintao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["os__jintao"] = "进讨",
  [":os__jintao"] = "锁定技，你使用【杀】无距离限制且次数+1。你出牌阶段使用的第一张【杀】伤害值基数+1，第二张【杀】不可响应。",

  ["$os__jintao1"] = "一雪前耻，誓报前仇！",
  ["$os__jintao2"] = "量敌而进，直讨吴境！",
}

jintao:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(jintao.name) and
      data.card.trueName == "slash" and player.phase == Player.Play then
      local use_events = #player.room.logic:getEventsOfScope(GameEvent.UseCard, 2, function (e)
        return e.data.from == player and e.data.card.trueName == "slash"
      end, Player.HistoryPhase)
      for i = 1, #use_events do
        if use_events[i].data == data then
          event:setCostData(self, { extra_data = i })
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local num = event:getCostData(self).extra_data
    if num == 1 then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    elseif num == 2 then
      data:setDisresponsive()
    end
  end,
})

jintao:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card)
    if player:hasSkill(jintao.name) and card and card.trueName == "slash" then
      return 1
    end
  end,
  bypass_distances = function (self, player, skill, card, to)
    if player:hasSkill(jintao.name) and card and card.trueName == "slash" then
      return 1
    end
  end,
})

return jintao
