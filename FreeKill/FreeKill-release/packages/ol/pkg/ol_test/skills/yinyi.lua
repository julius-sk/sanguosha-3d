
local yinyi = fk.CreateSkill {
  name = "ol__yinyi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ol__yinyi"] = "隐逸",
  [":ol__yinyi"] = "锁定技，一名角色使用本轮未使用过的牌名时，你摸一张牌并获得一个“逸”标记。"..
  "你每拥有一个“逸”，其他角色计算与你的距离+1（不超过游戏人数）。",

  ["@ol__yinyi"] = "逸",

  ["$ol__yinyi1"] = "",
  ["$ol__yinyi2"] = "",
}

yinyi:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yinyi.name) and
      data.extra_data and data.extra_data.ol__yinyi
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@ol__yinyi", 1)
    player:drawCards(1, yinyi.name)
  end,

  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(yinyi.name, true) and
      not table.contains(player:getTableMark("ol__yinyi-round"), data.card.trueName)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addTableMark(player, "ol__yinyi-round", data.card.trueName)
    data.extra_data = data.extra_data or {}
    data.extra_data.ol__yinyi = true
  end,
})

yinyi:addEffect("distance", {
  correct_func = function (self, from, to, card)
    if to:hasSkill(yinyi.name) then
      return math.min(to:getMark("@ol__yinyi"), #Fk:currentRoom().players)
    end
  end,
})

return yinyi
