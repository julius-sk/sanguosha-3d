
local huben = fk.CreateSkill {
  name = "ofl__weisi_huben&",
}

Fk:loadTranslationTable{
  ["ofl__weisi_huben&"] = "虎贲",
  [":ofl__weisi_huben&"] = "出牌阶段限一次，你可以将一张牌当【杀】使用或打出，若造成伤害，此【杀】不计次数。",

  ["#ofl__weisi_huben&"] = "虎贲：将一张牌当【杀】使用，若造成伤害则不计次数",
}

huben:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#ofl__weisi_huben&",
  pattern = "slash",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return nil end
    local c = Fk:cloneCard("slash")
    c.skillName = huben.name
    c:addSubcards(cards)
    return c
  end,
  enabled_at_play = function (self, player)
    return player.phase == Player.Play and player:usedSkillTimes(huben.name, Player.HistoryPhase) == 0
  end,
  enabled_at_response = function (self, player, response)
    return player.phase == Player.Play and player:usedSkillTimes(huben.name, Player.HistoryPhase) == 0
  end,
})

huben:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, huben.name) and
      data.damageDealt and not data.extraUse
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
    player:addCardUseHistory(data.card.trueName, -1)
  end,
})

return huben
