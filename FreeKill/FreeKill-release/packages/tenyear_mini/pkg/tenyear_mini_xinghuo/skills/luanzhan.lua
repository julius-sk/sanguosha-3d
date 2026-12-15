
local luanzhan = fk.CreateSkill{
  name = "ty_m__luanzhan",
}

Fk:loadTranslationTable{
  ["ty_m__luanzhan"] = "乱战",
  [":ty_m__luanzhan"] = "当你使用【杀】或黑色普通锦囊牌指定目标后，你获得一个“乱战”标记。"..
  "若乱战标记大于目标角色手牌数，该角色不能响应此牌。当你造成伤害后，你移去一个“乱战”标记并摸一张牌。",

  ["@ty_m__luanzhan"] = "乱战",

  ["$ty_m__luanzhan1"] = "",
  ["$ty_m__luanzhan2"] = "",
}

luanzhan:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(luanzhan.name) and data.firstTarget and
      (data.card.trueName == "slash" or (data.card.color == Card.Black and data.card:isCommonTrick()))
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@ty_m__luanzhan", 1)
  end,

  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(luanzhan.name) and
      player:getMark("@ty_m__luanzhan") > data.to:getHandcardNum()
  end,
  on_refresh = function (self, event, target, player, data)
    data:setDisresponsive(data.to)
  end,
})

luanzhan:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(luanzhan.name) and
      player:getMark("@ty_m__luanzhan") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:removePlayerMark(player, "@ty_m__luanzhan", 1)
    player:drawCards(1, luanzhan.name)
  end,
})

luanzhan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@ty_m__luanzhan", 0)
end)

return luanzhan
