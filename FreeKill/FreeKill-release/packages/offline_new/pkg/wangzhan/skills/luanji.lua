
local luanji = fk.CreateSkill{
  name = "wzzz__luanji",
}

Fk:loadTranslationTable{
  ["wzzz__luanji"] = "乱击",
  [":wzzz__luanji"] = "出牌阶段限一次，你可以将两张手牌当【万箭齐发】使用。当其他角色打出【闪】响应你使用的【万箭齐发】时，"..
  "若你的手牌数小于你的手牌上限，你可以摸一张牌。你于回合内杀死一名角色时，本回合手牌上限+2。",

  ["#wzzz__luanji"] = "乱击：将两张手牌当【万箭齐发】使用",
  ["#wzzz__luanji_draw"] = "乱击：你可以摸一张牌",

  ["$wzzz__luanji1"] = "放箭！放箭！",
  ["$wzzz__luanji2"] = "箭支充足，尽管取用！",
}

luanji:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#wzzz__luanji",
  filter_pattern = {
    min_num = 2,
    max_num = 2,
    pattern = ".|.|.|^equip",
  },
  handly_pile = true,
  view_as = function(self, player, cards)
    if #cards ~= 2 then return end
    local card = Fk:cloneCard("archery_attack")
    card:addSubcards(cards)
    return card
  end,
  enabled_at_play = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
})

luanji:addEffect(fk.CardResponding, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(luanji.name) and
      data.card.name == "jink" and
      data.responseToEvent and data.responseToEvent.from == player and
      data.responseToEvent.card.trueName == "archery_attack" and
      player:getHandcardNum() < player:getMaxCards()
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = luanji.name,
      prompt = "#wzzz__luanji_draw",
    })
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, luanji.name)
  end,
})

luanji:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(luanji.name) and
      data.killer == player and player.room:getCurrent() == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, 2)
  end,
})

return luanji
