
local jiaoshi = fk.CreateSkill {
  name = "mini__jiaoshi",
  attached_skill_name = "mini__jiaoshi&"
}

Fk:loadTranslationTable{
  ["mini__jiaoshi"] = "搅史",
  [":mini__jiaoshi"] = "每名角色的出牌阶段限一次，其可以将一张牌当【酒】使用。"..
  "若如此做，此回合结束时，其每使用过一张基本牌指定自己为目标，你摸一张牌。",

  ["#mini__jiaoshi"] = "搅史：你可以将一张牌当【酒】使用",

  ["$mini__jiaoshi1"] = "一家人怎么能说两家话。",
  ["$mini__jiaoshi2"] = "我好心来劝，反成了罪过了。",
}

jiaoshi:addEffect("viewas", {
  pattern = "analeptic",
  prompt = "#mini__jiaoshi",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("analeptic")
    c:addSubcards(cards)
    c.skillName = jiaoshi.name
    return c
  end,
  enabled_at_play = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  enabled_at_response = function (self, player, response)
    return not response and player.phase == Player.Play and
      player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
})

jiaoshi:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(jiaoshi.name) and
      (target:usedSkillTimes(jiaoshi.name, Player.HistoryTurn) > 0 or
      target:usedSkillTimes(jiaoshi.attached_skill_name, Player.HistoryTurn) > 0)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local n = #room.logic:getEventsOfScope(GameEvent.UseCard, 999, function (e)
      return e.data.from == target and table.contains(e.data.tos, target)
    end, Player.HistoryTurn)
    player:drawCards(n, jiaoshi.name)
  end,
})

return jiaoshi
