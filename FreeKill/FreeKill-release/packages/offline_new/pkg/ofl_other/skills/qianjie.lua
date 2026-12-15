
local qianjie = fk.CreateSkill{
  name = "ofl_ex__qianjie",
}

Fk:loadTranslationTable {
  ["ofl_ex__qianjie"] = "谦节",
  [":ofl_ex__qianjie"] = "你可以将装备牌当【无懈可击】使用。你拼点牌的点数改为K。",

  ["#ofl_ex__qianjie"] = "谦节：你可以将装备牌当【无懈可击】使用",
}

qianjie:addEffect("viewas", {
  anim_type = "control",
  pattern = "nullification",
  prompt = "#ofl_ex__qianjie",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|.|.|equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    return Fk:cloneCard("nullification", nil, nil, qianjie.name, cards)
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
  enabled_at_nullification = function (self, player, data)
    return not player:isNude() or #player:getHandlyIds() > 0
  end
})

qianjie:addEffect(fk.PindianCardsDisplayed, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qianjie.name) and
      (data.from == player or table.contains(data.tos, player))
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:changePindianNumber(data, player, 13, qianjie.name)
  end,
})

return qianjie
