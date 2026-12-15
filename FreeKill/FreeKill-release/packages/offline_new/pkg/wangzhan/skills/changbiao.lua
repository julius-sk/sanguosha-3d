
local changbiao = fk.CreateSkill{
  name = "wzzz__changbiao",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["wzzz__changbiao"] = "长标",
  [":wzzz__changbiao"] = "限定技，出牌阶段，你可以将任意张手牌当一张无距离限制的【杀】使用，若此【杀】造成过伤害，此阶段结束时，你摸等量的牌。",

  ["#wzzz__changbiao"] = "长标：你可以将任意张手牌当一张【杀】使用（无距离限制）",
  ["@wzzz__changbiao_draw-phase"] = "长标",

  ["$wzzz__changbiao1"] = "九黎之嗣，定要席卷中原！",
  ["$wzzz__changbiao2"] = "汝辈侵土戮民，当还以血肉！",
}

changbiao:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#wzzz__changbiao",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = math.huge,
    pattern = ".|.|.|^equip",
  },
  view_as = function(self, player, cards)
    if #cards < 1 then return end
    return Fk:cloneCard("slash", nil, nil, changbiao.name, cards)
  end,
  before_use = function(self, player, use)
    use.extra_data = use.extra_data or {}
    use.extra_data.wzzz__changbiao = player
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(changbiao.name, Player.HistoryGame) == 0
  end,
  enabled_at_response = Util.FalseFunc,
})

changbiao:addEffect(fk.EventPhaseEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and
      player:getMark("@wzzz__changbiao_draw-phase") > 0
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(player:getMark("@wzzz__changbiao_draw-phase"), changbiao.name)
  end,
})

changbiao:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return (data.extra_data or {}).wzzz__changbiao == player and data.damageDealt and not player.dead
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@wzzz__changbiao_draw-phase", #data.card.subcards)
  end,
})

changbiao:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    return table.contains(card.skillNames, changbiao.name)
  end,
})

return changbiao
