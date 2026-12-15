local zongshi = fk.CreateSkill{
  name = "mini_ex__zongshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini_ex__zongshi"] = "宗室",
  [":mini_ex__zongshi"] = "锁定技，你的手牌上限+3。准备阶段，若你的手牌数不小于体力值，本回合你使用【杀】无距离次数限制。",

  ["@@mini_ex__zongshi-turn"] = "宗室",

  ["$mini_ex__zongshi1"] = "尽吾所能，扶兴汉室。",
  ["$mini_ex__zongshi2"] = "刘氏基业，千秋万载。",
}

zongshi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Start and player:hasSkill(zongshi.name) and
    player:getHandcardNum() >= player.hp
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@@mini_ex__zongshi-turn")
  end,
})

zongshi:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(zongshi.name) then
      return 3
    end
  end,
})

zongshi:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and card.trueName == "slash" and player:getMark("@@mini_ex__zongshi-turn") > 0
  end,
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card.trueName == "slash" and player:getMark("@@mini_ex__zongshi-turn") > 0
  end,
})

return zongshi
