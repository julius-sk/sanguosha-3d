
local jiuchi = fk.CreateSkill{
  name = "wzzz__jiuchi",
}

Fk:loadTranslationTable{
  ["wzzz__jiuchi"] = "酒池",
  [":wzzz__jiuchi"] = "你可以将一张♠牌当【酒】使用；你使用【酒】无次数限制。你使用的受【酒】影响的【杀】造成伤害后，"..
  "本回合〖崩坏〗失效。",

  ["#wzzz__jiuchi"] = "酒池：你可以将一张♠牌当【酒】使用",

  ["$wzzz__jiuchi1"] = "嗯呵呵呵呵呵！倒酒！倒酒！",
  ["$wzzz__jiuchi2"] = "好酒，痛快！",
}

jiuchi:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "analeptic",
  prompt = "#wzzz__jiuchi",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|spade",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return nil end
    local c = Fk:cloneCard("analeptic")
    c.skillName = jiuchi.name
    c:addSubcard(cards[1])
    return c
  end,
})

jiuchi:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope)
    return player:hasSkill(jiuchi.name) and skill.trueName == "analeptic_skill" and scope == Player.HistoryTurn
  end,
})

jiuchi:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(jiuchi.name) and data.card.skill.trueName == "analeptic_skill"
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})

jiuchi:addEffect(fk.Damage, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(jiuchi.name) and data.card and data.card.trueName == "slash" and
      player:hasSkill("benghuai") then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local drankBuff = use_event and (use_event.data.extra_data or {}).drankBuff or 0
        return drankBuff > 0
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:invalidateSkill(player, "benghuai", "-turn", jiuchi.name)
  end,
})

return jiuchi