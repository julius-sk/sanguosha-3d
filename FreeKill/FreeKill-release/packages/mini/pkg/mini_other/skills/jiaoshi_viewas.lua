local jiaoshi_viewas = fk.CreateSkill {
  name = "mini__jiaoshi&",
}

Fk:loadTranslationTable{
  ["mini__jiaoshi&"] = "搅史",
  [":mini__jiaoshi&"] = "出牌阶段限一次，你可以将一张牌当【酒】使用。",
}

jiaoshi_viewas:addEffect("viewas", {
  mute = true,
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
    c.skillName = "mini__jiaoshi"
    return c
  end,
  enabled_at_play = function (self, player)
    return player:usedEffectTimes(jiaoshi_viewas.name, Player.HistoryPhase) == 0 and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p:hasSkill("mini__jiaoshi")
      end)
  end,
  enabled_at_response = function (self, player, response)
    return not response and player.phase == Player.Play and
      player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p:hasSkill("mini__jiaoshi")
      end)
  end,
})

return jiaoshi_viewas
